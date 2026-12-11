---------------- DVD window animation ----------------
-- Set ups a timer that updates all floating windows
-- that contain the tag "dvd" to move in a pong style.
-- Each window is locked to its monitor. 

local MOVE_FACTOR = 3
local TICK_MS = 16
local dirs = { -1, 1 }
local windows_states = {}

local function dvd_tick()
  local windows = hl.get_windows({
    tag = "dvd",
    floating = true
  })

  for _, w in ipairs(windows) do
    local id = w.stable_id

    if windows_states[id] == nil then
      windows_states[id] = {
        x = dirs[math.random(#dirs)],
        y = dirs[math.random(#dirs)]
      }
    end

    local mon_start_x = w.monitor.x
    local mon_start_y = w.monitor.y
    local mon_end_x = w.monitor.width + mon_start_x
    local mon_end_y = w.monitor.height + mon_start_y

    if w.at.x + w.size.x >= mon_end_x or w.at.x <= mon_start_x then
      windows_states[id].x = windows_states[id].x * -1
    end

    if w.at.y + w.size.y >= mon_end_y or w.at.y <= mon_start_y then
      windows_states[id].y = windows_states[id].y * -1
    end

    hl.dispatch(hl.dsp.window.move({
      x = windows_states[id].x * MOVE_FACTOR,
      y = windows_states[id].y * MOVE_FACTOR,
      relative = true,
      window = w
    }))
  end
end

local timer = hl.timer(dvd_tick, { timeout = TICK_MS, type = "repeat" })

return {
  -- access to the timer object
  timer = timer,
  -- function that tags the current window with 'dvd'
  toggle_window = function()
    hl.dispatch(hl.dsp.window.tag({ tag = "dvd" }))
    hl.notification.create({
      text = "Toggling DVD mode for current window",
      font_size = 17,
      timeout = 2000,
      icon = "info",
      color = "rgb(ff44ff)"
    })
  end
}
