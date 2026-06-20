#!/usr/bin/env ruby
# frozen_string_literal: true

require "csv"
require "fileutils"

root = File.expand_path("..", __dir__)
cue_path = File.join(root, "production_audio/full_short_temp_mix/full_short_dialogue_cues.csv")
out_dir = File.join(root, "production_audio/full_short_temp_mix/clear_dialogue")
FileUtils.rm_rf(out_dir)
FileUtils.mkdir_p(out_dir)

voice_map = {
  "William" => ["Reed (English (US))", 172],
  "Jordan" => ["Rocko (English (US))", 176],
  "Maya" => ["Shelley (English (US))", 172],
  "Mr. Reyes" => ["Daniel", 160],
  "Lead Agent" => ["Daniel", 154],
  "Agent 2" => ["Reed (English (UK))", 154],
  "Director" => ["Samantha", 156],
  "Narrator" => ["Samantha", 148],
  "Intercom" => ["Fred", 150]
}

count = 0
CSV.foreach(cue_path, headers: true) do |row|
  character = row.fetch("character")
  voice, rate = voice_map.fetch(character) { [row.fetch("voice"), row.fetch("rate").to_i] }
  output = File.join(out_dir, "#{row.fetch("line_id")}.aiff")
  command = [
    "say",
    "-v", voice,
    "-r", rate.to_s,
    "-o", output,
    "--",
    row.fetch("text")
  ]
  system(*command) || abort("Failed generating #{row.fetch("line_id")}")
  count += 1
end

puts "Wrote #{count} clearer dialogue files to #{out_dir}"
