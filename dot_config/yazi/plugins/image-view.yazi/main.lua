--- @since 26.1.22
-- image-view.yazi — fit / fill width / fill height / 1:1, zoom and pan for image previews.
--
-- Yazi itself only shrinks images, so anything that has to be enlarged or cropped is
-- rendered by ImageMagick (`magick`); everything else goes through Yazi's fast path.
--
-- Actions (see keymap.toml): fit | width | height | original | reset
--                            zoom <steps> | pan <x> <y> | zoom-out-or-link
-- `seek` (J/K, mouse wheel over the preview) pans up and down.

local ZOOM_STEP = 1.25 -- one zoom step = 25%
local PAN_STEP = 0.25 -- one pan step = a quarter of the visible part
local MAX_SCALE = 32 -- never enlarge a source pixel more than this
local MIN_SIDE = 32 -- never shrink the longer side below this many pixels
local FIT_MAX_SCALE = 8 -- "fit" keeps tiny icons from becoming a full-pane blur
local ICONS = { fit = "fit", width = "↔", height = "↕", original = "1:1" }

local function clamp(min, x, max) return math.max(min, math.min(x, max)) end

-- Center of the visible part, as a fraction of the image; `visible` is the visible fraction
local function clamp_center(c, visible)
	if visible >= 1 then
		return 0.5
	end
	return clamp(visible / 2, c, 1 - visible / 2)
end

local function place(st, url)
	st.url, st.zoom, st.fx, st.fy, st.scale = url, 0, 1, 1, nil
	st.cx, st.cy = 0.5, st.mode == "width" and 0 or 0.5 -- tall images start from the top
end

-- The mode is kept while you browse; zoom and position start over on every file
local get = ya.sync(function(st, url)
	st.mode = st.mode or "fit"
	if st.url ~= url then
		place(st, url)
	end
	return { mode = st.mode, zoom = st.zoom, cx = st.cx, cy = st.cy }
end)

-- Remember what was really shown: pan steps, zoom limits and the status line need it
local shown = ya.sync(function(st, url, v)
	if st.url == url then
		st.zoom, st.scale, st.fx, st.fy, st.cx, st.cy = v.zoom, v.scale, v.fx, v.fy, v.cx, v.cy
	end
end)

local swap_tmp = ya.sync(function(st, new)
	local old = st.tmp
	st.tmp = new
	return old
end)

local act = ya.sync(function(st, action, a, b)
	local h = cx.active.current.hovered
	local url = h and tostring(h.url)
	local on_image = url ~= nil and st.url == url

	if action == "zoom-out-or-link" then
		if not on_image then
			return ya.emit("link", {})
		end
		action, a = "zoom", -1
	end

	if ICONS[action] then
		st.mode = action
		if url then
			place(st, url)
		end
	elseif not on_image then
		return
	elseif action == "reset" then
		place(st, url)
	elseif action == "zoom" then
		st.zoom = st.zoom + (a or 1)
	elseif action == "pan" then
		st.cx = clamp_center(st.cx + (a or 0) * PAN_STEP * st.fx, st.fx)
		st.cy = clamp_center(st.cy + (b or 0) * PAN_STEP * st.fy, st.fy)
	else
		return
	end
	ya.emit("peek", { 0, only_if = h.url, force = true })
end)

-- Pane size in pixels, and the size of one cell
local function canvas(area)
	local cw, ch = rt.term.cell_size()
	if not cw then
		return
	end
	return math.min(rt.preview.max_width, math.floor(area.w * cw)),
		math.min(rt.preview.max_height, math.floor(area.h * ch)),
		cw,
		ch
end

-- Everything about what to draw; `w`, `h` is the image size, `pw`, `ph` the pane size
local function layout(v, w, h, pw, ph)
	local base
	if v.mode == "width" then
		base = pw / w
	elseif v.mode == "height" then
		base = ph / h
	elseif v.mode == "original" then
		base = 1
	else
		base = math.min(pw / w, ph / h, FIT_MAX_SCALE)
	end

	-- Stop at the limits, so extra key presses don't pile up
	local max = math.max(base, MAX_SCALE)
	local min = math.min(base, MIN_SIDE / math.max(w, h))
	local hi = math.floor(math.log(max / base) / math.log(ZOOM_STEP) + 1e-6)
	local lo = math.ceil(math.log(min / base) / math.log(ZOOM_STEP) - 1e-6)
	local zoom = clamp(lo, v.zoom, hi)

	local scale = base * ZOOM_STEP ^ zoom
	local vw, vh = math.max(1, w * scale), math.max(1, h * scale) -- the whole image, scaled
	local ow, oh = math.min(pw, math.floor(vw + 0.5)), math.min(ph, math.floor(vh + 0.5)) -- its visible part
	local fx, fy = math.min(1, ow / vw), math.min(1, oh / vh)
	return {
		zoom = zoom, scale = scale, vw = vw, vh = vh, ow = ow, oh = oh, fx = fx, fy = fy,
		cx = clamp_center(v.cx, fx), cy = clamp_center(v.cy, fy),
	}
end

local function render(src, w, h, l, tmp)
	-- Visible part in source pixels
	local sw, sh = clamp(1, math.floor(w * l.fx + 0.5), w), clamp(1, math.floor(h * l.fy + 0.5), h)
	local sx = clamp(0, math.floor((l.cx - l.fx / 2) * w + 0.5), w - sw)
	local sy = clamp(0, math.floor((l.cy - l.fy / 2) * h + 0.5), h - sh)

	local filters = { nearest = "point", ["catmull-rom"] = "catrom", lanczos3 = "lanczos", gaussian = "gaussian" }
	-- stylua: ignore
	local output, err = Command("magick"):arg {
		"-define", "filename:literal=true", "-define", "image:frames=0", tostring(src),
		"-auto-orient", "+profile", "!icc,*", -- keep the color profile, Yazi applies it
		"-crop", string.format("%dx%d+%d+%d", sw, sh, sx, sy), "+repage",
		"-filter", filters[rt.preview.image_filter] or "triangle",
		"-resize", string.format("%dx%d!", l.ow, l.oh),
		"-depth", "8", "-define", "png:compression-level=1",
		"PNG:" .. tmp,
	}:output()

	if not output then
		return Err("Failed to start `magick` (brew install imagemagick): %s", err)
	elseif not output.status.success then
		return Err("`magick` failed: %s", output.stderr)
	end
end

local M = {}

function M:setup(opts)
	opts = opts or {}
	ya.sync(function(st) st.mode = ICONS[opts.mode] and opts.mode or "fit" end)()

	-- Status line: mode and real scale of the hovered image, e.g. "↔ 148%"
	local label = ya.sync(function(st)
		local h = cx.active.current.hovered
		if not h or not st.scale or st.url ~= tostring(h.url) then
			return ""
		end
		return ui.Line {
			ui.Span(string.format(" %s %d%% ", ICONS[st.mode], math.floor(st.scale * 100 + 0.5))):fg("cyan"),
		}
	end)
	Status:children_add(function() return label() end, 500, Status.RIGHT)
end

function M:peek(job)
	local start = os.clock()
	local pw, ph, cw, ch = canvas(job.area)
	local converter = job.args[1] -- "magick" / "svg": formats Yazi can't decode by itself
	if not pw then
		return require(converter or "image"):peek(job) -- the terminal doesn't report its cell size
	end

	local cache = ya.file_cache(job)
	if converter then
		local ok, err = require(converter):preload(job)
		if not ok or err then
			return ya.preview_widget(job, err)
		end
	end

	local path = Url(job.file.path)
	local small = cache and ya.image_info(cache)
	local info, err = small, nil
	if converter then
		path = cache
	else
		info, err = ya.image_info(path)
	end
	if not info then
		return ya.preview_widget(job, err or Err("Can't read the image"))
	end

	local w, h = info.w, info.h
	if not converter and (info.ori or 1) >= 5 then
		w, h = h, w -- rotated by EXIF
	end

	local url = tostring(job.file.url)
	local l = layout(get(url), w, h, pw, ph)

	-- The cached copy is smaller and faster; use it while it has enough detail
	local src, iw, ih = path, w, h
	if small and small.w + 1 >= math.min(l.vw, w) then
		src, iw, ih = cache, small.w, small.h
	end

	ya.sleep(math.max(0, rt.preview.image_delay / 1000 + start - os.clock()))

	local tmp
	if l.scale > 1 or l.fx < 1 or l.fy < 1 then
		tmp = os.tmpname()
		local old = swap_tmp(tmp) -- left over when a preview was interrupted
		if old then
			fs.remove("file", Url(old))
		end
		err = render(src, iw, ih, l, tmp)
		if err then
			return ya.preview_widget(job, err)
		end
		src = Url(tmp)
	end

	-- Center it in the pane
	local cols, rows = math.min(job.area.w, math.ceil(l.ow / cw)), math.min(job.area.h, math.ceil(l.oh / ch))
	local _, show_err = ya.image_show(src, ui.Rect {
		x = job.area.x + (job.area.w - cols) // 2,
		y = job.area.y + (job.area.h - rows) // 2,
		w = cols,
		h = rows,
	})

	if tmp then
		swap_tmp(nil)
		fs.remove("file", Url(tmp))
	end
	shown(url, l)
	ya.preview_widget(job, show_err)
end

function M:seek(job) act("pan", 0, job.units > 0 and 1 or -1) end

function M:entry(job) act(job.args[1], tonumber(job.args[2]), tonumber(job.args[3])) end

return M
