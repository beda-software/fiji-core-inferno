#!/usr/bin/env ruby
# frozen_string_literal: true

require 'json'

Dir.glob('configs/*/config.json').sort.each do |path|
  slug = File.basename(File.dirname(path))
  version = JSON.parse(File.read(path)).dig('ig', 'version')
  puts "#{slug} #{version}"
end
