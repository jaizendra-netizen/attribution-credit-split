require "spec"
require "../src/split"

describe AttributionCreditSplit do
  it "first and last touch give everything to one touch" do
    AttributionCreditSplit.weights("first", 3).should eq [1.0, 0.0, 0.0]
    AttributionCreditSplit.weights("last", 3).should eq [0.0, 0.0, 1.0]
  end

  it "linear is equal" do
    AttributionCreditSplit.weights("linear", 4).should eq [0.25, 0.25, 0.25, 0.25]
  end

  it "u-shaped is 40/20/40 with the middle shared" do
    w = AttributionCreditSplit.weights("u-shaped", 4)
    w[0].should eq 0.4
    w[3].should eq 0.4
    w[1].should be_close(0.1, 1e-9)
    w.sum.should be_close(1.0, 1e-9)
  end

  it "u-shaped with one or two touches" do
    AttributionCreditSplit.weights("u-shaped", 1).should eq [1.0]
    AttributionCreditSplit.weights("u-shaped", 2).should eq [0.5, 0.5]
  end

  it "weights always add up to one" do
    AttributionCreditSplit::MODELS.each do |m|
      (1..9).each { |n| AttributionCreditSplit.weights(m, n).sum.should be_close(1.0, 1e-9) }
    end
  end

  it "adds up credit per channel when a channel repeats" do
    r = AttributionCreditSplit.split("linear", 900.0, ["email", "linkedin", "email"])
    r.should eq [{"email", 600.0}, {"linkedin", 300.0}]
  end

  it "rejects bad input" do
    expect_raises(ArgumentError) { AttributionCreditSplit.weights("magic", 3) }
    expect_raises(ArgumentError) { AttributionCreditSplit.weights("linear", 0) }
    expect_raises(ArgumentError) { AttributionCreditSplit.split("linear", -1.0, ["a"]) }
  end
end
