# frozen_string_literal: true

require_relative '../fuse_helper'

describe 'HelloFS' do
  include FFI::Libfuse::TestHelper

  let(:fs) { 'sample/hello_fs.rb' }
  let(:args) { %w[] }

  it 'says hello

' do
    act_stdout, act_stderr, status = run_filesystem(fs, *args) do |mnt|
      d = Pathname.new("#{mnt}")
      f = d + 'hello.txt'

      expect(d.exist?).must_equal(true, "#{d} will exist")
      expect(d.entries).must_include(f.basename, "#{f} will be listed in #{d}")
      expect(f.exist?).must_equal(true, "#{f} will exist")
      expect(f.read).must_equal("Hello World!\n")
    end
    expect(act_stdout).must_match('')
    expect(status).must_equal(0,"Expected 0 status. Errors...\n#{act_stderr}")
  end

  it 'exits with status 1 on invalid options' do
    _act_stdout, act_stderr, status = run_filesystem(fs, '-o', 'subject=X')
    expect(act_stderr).must_match(/subject option must be at least 2 characters/)
    expect(act_stderr).wont_match(/NoMethodError/)
    expect(status).must_equal(1, "Expected 1 status. Errors...\n#{act_stderr}")
  end
end