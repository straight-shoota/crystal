require "./spec_helper"

describe "`crystal build`" do
  it "builds hello world with empty prelude" do
    with_temp_executable "hello-world" do |output_path|
      fixture = fixture_path("empty-hello-world.cr")

      # Build the program
      crystal("build", "--prelude=empty", "-o", output_path, fixture)
        .should(be_success)

      File::Info.executable?(output_path).should be_true

      # Run the built program
      Process.capture_result(output_path)
        .should(be_success)
        .output.should(eq("hello world\n"))
    end
  end

  it "builds hello world in release mode" do
    with_temp_executable "hello-world-release" do |output_path|
      fixture = fixture_path("hello-world.cr")

      crystal("build", "--release", "-o", output_path, fixture)
        .should(be_success)

      File::Info.executable?(output_path).should be_true

      Process.capture_result(output_path)
        .should(be_success)
        .output.should(eq("hello world\n"))
    end
  end

  it "syntax error" do
    crystal("build", fixture_path("syntax-error.cr.txt"))
      .should(be_failure(1))
      .error.should(contain("Error: Unterminated string literal"))
  end

  it "semantic error" do
    crystal("build", fixture_path("semantic-error.cr"))
      .should(be_failure(1))
      .error.should(contain("Error: undefined method 'frobulate' for Int32"))
  end

  it "cross-compiles with explicit output filename" do
    with_tempfile "hello-world.o" do |output_path|
      fixture = fixture_path("empty-hello-world.cr")

      crystal("build", "--prelude=empty", "--cross-compile", "-o", output_path, fixture)
        .should(be_success)

      File.exists?(output_path).should be_true
      File::Info.executable?(output_path).should be_false
    end
  end

  describe "cache dir" do
    it "creates cache dir if not exists" do
      with_tempfile("cache-dir", "hello.o") do |cache_dir, output_path|
        fixture = fixture_path("empty-hello-world.cr")
        Dir.mkdir_p(File.dirname(cache_dir))
        crystal("build", "--prelude=empty", "-o", output_path, fixture, env: {"CRYSTAL_CACHE_DIR" => cache_dir})
          .should(be_success)
        Dir.exists?(cache_dir).should(be_true)
      end
    end

    it "fails when cache dir cannot be created" do
      with_tempfile("cache-dir", "hello.o") do |cache_dir, output_path|
        fixture = fixture_path("empty-hello-world.cr")
        Dir.mkdir_p(File.dirname(cache_dir))
        File.touch(cache_dir)

        crystal("build", "--prelude=empty", "-o", output_path, fixture, env: {"CRYSTAL_CACHE_DIR" => cache_dir})
          .should(be_failure)
          .error.should contain "Failed to lock compiler cache"
      end
    end

    it "fails when cache dir is not writable" do
      pending! if {{ flag?(:win32) }}
      with_tempfile("cache-dir", "hello.o") do |cache_dir, output_path|
        fixture = fixture_path("empty-hello-world.cr")
        Dir.mkdir_p(cache_dir, 0o444) # make cache dir read-only

        crystal("build", "--prelude=empty", "-o", output_path, fixture, env: {"CRYSTAL_CACHE_DIR" => cache_dir})
          .should(be_failure)
          .error.should contain "Failed to lock compiler cache"
      ensure
        File.chmod(cache_dir, :owner_write)
      end
    end
  end
end
