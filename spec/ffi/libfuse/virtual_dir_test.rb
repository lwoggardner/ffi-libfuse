# frozen_string_literal: true

require_relative '../../spec_helper'
require_relative '../../../lib/ffi/libfuse'
require_relative '../../../lib/ffi/libfuse/filesystem/virtual_fs'

describe 'FFI::Libfuse::Filesystem::VirtualDir timestamps' do # rubocop:disable Metrics/BlockLength
  let(:ctx) { Struct.new(:uid, :gid, :umask).new(0, 0, 0o022) }
  let(:past) { Time.at(1_000_000) }
  let(:root) do
    FFI::Libfuse::Filesystem::VirtualDir.new.init_node(0o755, ctx: ctx, now: past).tap do |dir|
      dir.mkdir('/sub', 0o755)
      dir.entries['sub'].virtual_stat.merge!(mtime: past, ctime: past)
      dir.virtual_stat.merge!(mtime: past, ctime: past)
    end
  end

  def stamps(dir)
    dir.virtual_stat.values_at(:mtime, :ctime)
  end

  def touched?(dir)
    stamps(dir).all? { |t| t > past }
  end

  it 'touches the directory on create' do
    root.create('/file', 0o644)
    _(touched?(root)).must_equal(true)
    _(touched?(root.entries['sub'])).must_equal(false)
  end

  it 'touches only the containing directory on mkdir in a subdirectory' do
    root.mkdir('/sub/inner', 0o755)
    _(touched?(root.entries['sub'])).must_equal(true)
    _(touched?(root)).must_equal(false)
  end

  it 'touches the directory on symlink, link, unlink and rmdir' do
    root.create('/file', 0o644)
    { symlink: ['target', '/lnk'], link: ['/file', '/hard'], unlink: ['/lnk'], rmdir: ['/sub'] }.each do |op, args|
      root.virtual_stat.merge!(mtime: past, ctime: past)
      root.public_send(op, *args)
      expect(touched?(root)).must_equal(true, "#{op} should touch directory")
    end
  end

  it 'touches source and target directories on rename' do
    root.mkdir('/other', 0o755)
    root.create('/file', 0o644)
    [root, root.entries['sub'], root.entries['other']].each { |d| d.virtual_stat.merge!(mtime: past, ctime: past) }
    root.rename('/file', '/sub/file')
    _(touched?(root)).must_equal(true)
    _(touched?(root.entries['sub'])).must_equal(true)
    _(touched?(root.entries['other'])).must_equal(false)
  end

  it 'sets ctime to now, not the supplied mtime, on utimens' do
    root.utimens('/', nil, past)
    _(root.virtual_stat[:mtime]).must_equal(past)
    _(root.virtual_stat[:ctime]).must_be :>, past
  end
end
