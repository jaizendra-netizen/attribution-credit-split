require "option_parser"
require "./split"

USAGE = <<-TXT
attribution-credit-split: share one won deal's revenue across its touchpoints.
More: https://www.onegtmlab.dev/glossary/attribution-model

  attribution-credit-split --model u-shaped --revenue 12000 --touches linkedin,webinar,email,demo
  models: first, last, linear, u-shaped
TXT

def run(argv : Array(String), io : IO = STDOUT) : Int32
  model = "linear"
  revenue = -1.0
  touches = [] of String
  parser = OptionParser.new do |p|
    p.on("--model M", "") { |m| model = m }
    p.on("--revenue R", "") { |r| revenue = r.to_f? || raise ArgumentError.new("revenue must be a number") }
    p.on("--touches LIST", "") { |l| touches = l.split(",").map(&.strip).reject(&.empty?) }
    p.invalid_option { |f| raise ArgumentError.new("unknown option #{f}") }
  end
  parser.parse(argv)
  if revenue < 0 || touches.empty?
    io.puts USAGE
    return argv.empty? ? 0 : 2
  end
  rows = AttributionCreditSplit.split(model, revenue, touches)
  io.puts "model #{model}, revenue #{revenue.round(2)}, #{touches.size} touches"
  rows.each do |(channel, credit)|
    io.puts "#{channel.ljust(12)} #{credit.round(2).to_s.rjust(10)}  #{(100 * credit / revenue).round(1)}%"
  end
  0
rescue e : ArgumentError | OptionParser::Exception
  io.puts "error: #{e.message}"
  1
end

exit run(ARGV) if PROGRAM_NAME.ends_with?("attribution-credit-split")
