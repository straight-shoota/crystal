require "./spec_helper"

describe "`crystal env`" do
  it "prints all env vars" do
    crystal("env")
      .should(be_success)
      .output
      .should(contain "CRYSTAL_PATH=")
      .should(contain "CRYSTAL_LIBRARY_PATH=")
      .should(contain "CRYSTAL_CACHE_DIR=")
      .should(contain "CRYSTAL_VERSION=")
  end

  it "prints var" do
    crystal("env", "CRYSTAL_VERSION")
      .should(be_success)
      .output.should(match(/^\d+\.\d+\.\d+(-dev)?$/))
  end

  it "prints var from ENV" do
    crystal("env", "CRYSTAL_PATH", env: {"CRYSTAL_PATH" => "crystal-path"})
      .should(be_success)
      .output.should(eq "crystal-path\n")
  end

  it "prints multiple vars" do
    crystal("env", "CRYSTAL_VERSION", "CRYSTAL_PATH", env: {"CRYSTAL_PATH" => "crystal-path"})
      .should(be_success)
      .output.should(match(/^\d+\.\d+\.\d+(-dev)?\ncrystal-path\n$/))
  end

  it "does not create cache dir in default location" do
    with_tempfile("home-cache") do |home_cache|
      env = {
        "CRYSTAL_CACHE_DIR"                                       => nil,
        {{ flag?(:windows) ? "LOCALAPPDATA" : "XDG_CACHE_HOME" }} => home_cache,
      }
      Dir.exists?(home_cache).should(be_false)
      cache_dir = crystal("env", "CRYSTAL_CACHE_DIR", env: env)
        .should(be_success)
        .output.chomp
      Path[cache_dir].parents.should contain(Path[home_cache])
      Dir.exists?(cache_dir).should(be_false)
    end
  end

  it "does not create CRYSTAL_CACHE_DIR" do
    with_tempfile("cache-dir") do |cache_dir|
      Dir.exists?(cache_dir).should(be_false)
      crystal("env", "CRYSTAL_CACHE_DIR", env: {"CRYSTAL_CACHE_DIR" => cache_dir})
        .should(be_success)
        .output.should(eq "#{cache_dir}\n")
      Dir.exists?(cache_dir).should(be_false)
    end
  end
end
