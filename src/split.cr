# Split revenue credit across the touchpoints of one won deal.
module AttributionCreditSplit
  VERSION = "1.0.0"
  MODELS  = ["first", "last", "linear", "u-shaped"]

  # Returns one weight per touch; the weights add up to 1.
  def self.weights(model : String, n : Int32) : Array(Float64)
    raise ArgumentError.new("need at least one touch") if n < 1
    case model
    when "first"
      Array(Float64).new(n) { |i| i == 0 ? 1.0 : 0.0 }
    when "last"
      Array(Float64).new(n) { |i| i == n - 1 ? 1.0 : 0.0 }
    when "linear"
      Array(Float64).new(n, 1.0 / n)
    when "u-shaped"
      # 40% first, 40% last, the other 20% shared by the middle touches; one touch gets all, two touches 50/50.
      case n
      when 1 then [1.0]
      when 2 then [0.5, 0.5]
      else
        mid = 0.2 / (n - 2)
        Array(Float64).new(n) { |i| (i == 0 || i == n - 1) ? 0.4 : mid }
      end
    else
      raise ArgumentError.new("unknown model #{model} (use #{MODELS.join(", ")})")
    end
  end

  # Credit per touch, then added up per channel in order of first appearance.
  def self.split(model : String, revenue : Float64, touches : Array(String)) : Array({String, Float64})
    raise ArgumentError.new("revenue must be 0 or more") if revenue < 0
    w = weights(model, touches.size)
    totals = {} of String => Float64
    touches.each_with_index { |t, i| totals[t] = (totals[t]? || 0.0) + revenue * w[i] }
    totals.to_a
  end
end
