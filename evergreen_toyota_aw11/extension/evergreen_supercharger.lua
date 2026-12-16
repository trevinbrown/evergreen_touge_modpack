-- Evergreen AW11: supplemental SC12-style sound, independent of the FMOD bank.
local GAIN = 0.13
local REFERENCE_RPM = 3000
local function clamp(x, lo, hi)
  return math.max(lo, math.min(hi, x))
end

local filename = ac.getFolder(ac.FolderID.ContentCars) .. '/' ..
  ac.getCarID(car.index) .. '/extension/evergreen_sc12.wav'
local whine = ac.AudioEvent.fromFile({
  filename = filename,
  use3D = true,
  loop = true,
  minDistance = 1.5,
  maxDistance = 45
}, true)
whine:setPosition(vec3(0, 0.35, -0.65))
whine.cameraInteriorMultiplier = 0.85
whine.cameraExteriorMultiplier = 1.0
whine.volume = 0
local volume = 0

function script.update(dt)
  local rpm = math.max(0, car.rpm)
  local gas = clamp(car.gas, 0, 1)
  local rpmFade = clamp((rpm - 900) / 1600, 0, 1)
  local load = clamp((gas - 0.12) / 0.88, 0, 1)
  local target = GAIN * rpmFade * load ^ 1.35
  volume = volume + (target - volume) * (1 - math.exp(-math.max(0, dt) * 18))
  whine.pitch = clamp(rpm / REFERENCE_RPM, 0.35, 2.65)
  whine.volume = volume
  if rpm > 500 and volume > 0.0005 then
    if not whine:isPlaying() then whine:start() end
  elseif volume <= 0.0005 then
    if whine:isPlaying() then whine:stop() end
  end
end
