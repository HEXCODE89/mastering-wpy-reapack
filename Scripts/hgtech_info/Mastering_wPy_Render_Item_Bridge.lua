-- @description Mastering wPy - Render Selected Item via Python 5-Stage DSP Engine
-- @author hgtech.info
-- @version 1.0.0
-- @about
--   Sends the currently selected REAPER media item to the local Mastering wPy Python
--   5-stage DSP engine (Pedalboard + SciPy 4x Oversampling + PyLoudnorm ITU-R BS.1770-4),
--   exports a 24-bit/48kHz WAV master, and inserts it onto a new track for instant A/B comparison.
--   Created by hgtech.info

local function file_exists(path)
  local f = io.open(path, "r")
  if f then f:close() return true end
  return false
end

local function main()
  local item = reaper.GetSelectedMediaItem(0, 0)
  if not item then
    reaper.ShowMessageBox("Select an audio item in REAPER first.", "Mastering wPy Bridge", 0)
    return
  end

  local take = reaper.GetActiveTake(item)
  if not take or reaper.TakeIsMIDI(take) then
    reaper.ShowMessageBox("Selected item must be an audio take (WAV, FLAC, or AIFF).", "Mastering wPy Bridge", 0)
    return
  end

  local src = reaper.GetMediaItemTake_Source(take)
  local src_path = reaper.GetMediaSourceFileName(src, "")
  if src_path == "" then
    reaper.ShowMessageBox("Could not resolve audio source path.", "Mastering wPy Bridge", 0)
    return
  end

  local ok, user_csv = reaper.GetUserInputs(
    "Mastering wPy Python DSP Render",
    4,
    "Target LUFS (-16/-14/-9):,True Peak Ceiling (-2.0..-0.1):,Transformer (clean/nickel/iron/steel):,Python Executable Path:",
    "-14.0,-1.0,nickel,D:\\Mastering wPy\\.venv\\Scripts\\python.exe"
  )
  if not ok then return end

  local target_lufs, ceiling, transformer, py_exe = user_csv:match("([^,]+),([^,]+),([^,]+),(.+)")
  if not file_exists(py_exe) then
    py_exe = "python"
  end

  local base = src_path:gsub("%.[^%.]+$", "")
  local out_wav = base .. "_MASTER_wPy_24bit_48kHz.wav"
  local out_mp3 = base .. "_MASTER_wPy_320kbps.mp3"

  local cmd = string.format(
    '"%s" -m dsp.cli "%s" --wav-out "%s" --mp3-out "%s" --target-lufs %s --ceiling %s --transformer %s',
    py_exe, src_path, out_wav, out_mp3, target_lufs, ceiling, transformer
  )

  reaper.Undo_BeginBlock()
  local res = reaper.ExecProcess(cmd, 120000)
  if not file_exists(out_wav) then
    reaper.ShowMessageBox("Mastering wPy render failed.\nCommand:\n" .. cmd .. "\nOutput:\n" .. tostring(res), "Mastering wPy Bridge", 0)
    reaper.Undo_EndBlock("Mastering wPy Render (Failed)", -1)
    return
  end

  -- Insert mastered 24-bit/48kHz WAV onto a new track aligned with original item
  local item_pos = reaper.GetMediaItemInfo_Value(item, "D_POSITION")
  local track_count = reaper.CountTracks(0)
  reaper.InsertTrackAtIndex(track_count, true)
  local new_track = reaper.GetTrack(0, track_count)
  reaper.GetSetMediaTrackInfo_String(new_track, "P_NAME", "Mastering wPy Master", true)
  reaper.SetOnlyTrackSelected(new_track)
  reaper.SetEditCurPos(item_pos, false, false)
  reaper.InsertMedia(out_wav, 0)

  reaper.Undo_EndBlock("Mastering wPy 5-Stage Master", -1)
  reaper.UpdateArrange()
  reaper.ShowMessageBox(
    "Mastered 24-bit/48kHz WAV and 320kbps MP3 exported and imported onto new track!\n\nWAV: " .. out_wav .. "\nMP3: " .. out_mp3,
    "Mastering wPy (hgtech.info)",
    0
  )
end

main()
