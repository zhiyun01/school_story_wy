#!/usr/bin/env ruby
# frozen_string_literal: true

require "fileutils"
require "shellwords"

root = File.expand_path("..", __dir__)
cue_path = File.join(root, "production_audio/full_short_temp_mix/full_short_dialogue_cues.csv")
out_dir = File.join(root, "production_audio/full_short_temp_mix/temp_dialogue")
FileUtils.rm_rf(out_dir)
FileUtils.mkdir_p(out_dir)

lines = File.readlines(cue_path, chomp: true)
header = lines.shift
abort("Missing cue header") unless header&.start_with?("line_id,start_time,character,voice,rate,text")

count = 0
lines.each do |line|
  next if line.strip.empty?

  id, _start_time, _character, voice, rate, text = line.split(",", 6)
  abort("Bad cue row: #{line}") unless id && voice && rate && text

  output = File.join(out_dir, "#{id}.aiff")
  command = [
    "say",
    "-v", voice,
    "-r", rate,
    "-o", output,
    "--",
    text
  ]
  system(*command) || abort("Failed generating #{id}")
  count += 1
end

puts "Wrote #{count} temp dialogue files to #{out_dir}"
