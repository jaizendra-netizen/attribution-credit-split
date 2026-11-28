require "spec"
require "../src/cli"

describe "cli" do
  it "prints the split" do
    io = IO::Memory.new
    run(["--model", "u-shaped", "--revenue", "12000", "--touches", "linkedin,webinar,email,demo"], io).should eq 0
    io.to_s.should contain "linkedin"
    io.to_s.should contain "4800.0"
  end

  it "reports an unknown model" do
    io = IO::Memory.new
    run(["--model", "magic", "--revenue", "1", "--touches", "a"], io).should eq 1
    io.to_s.should contain "unknown model magic"
  end

  it "prints usage with no arguments" do
    io = IO::Memory.new
    run([] of String, io).should eq 0
    io.to_s.should contain "attribution-credit-split"
  end

  it "rejects a bad number" do
    io = IO::Memory.new
    run(["--revenue", "lots", "--touches", "a"], io).should eq 1
  end
end
