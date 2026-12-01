words = File.read(ARGV[0]).downcase.split
counts = words.tally
w, n = counts.min_by { |k, v| [-v, k] }
puts "#{words.size} #{counts.size} #{w} #{n}"
