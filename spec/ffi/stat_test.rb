# frozen_string_literal: true

require_relative '../spec_helper'
require_relative '../../lib/ffi/stat'

describe 'FFI::Stat' do
  it 'sets file mode' do
    stat = FFI::Stat.file(mode: 0o640, size: 10)
    expect(stat.mode).must_equal(FFI::Stat::S_IFREG | 0o640)
    expect(stat.file?).must_equal(true)
    expect(stat.directory?).must_equal(false)
    expect(stat.symlink?).must_equal(false)
  end

  it 'sets directory mode' do
    stat = FFI::Stat.dir(mode: 0o750)
    expect(stat.mode).must_equal(FFI::Stat::S_IFDIR | 0o750)
    expect(stat.file?).must_equal(false)
    expect(stat.directory?).must_equal(true)
    expect(stat.symlink?).must_equal(false)
  end

  it 'sets symlink mode' do
    stat = FFI::Stat.symlink(size: 10)
    expect(stat.mode).must_equal(FFI::Stat::S_IFLNK | 0o777)
    expect(stat.file?).must_equal(false)
    expect(stat.directory?).must_equal(false)
    expect(stat.symlink?).must_equal(true)
  end

  # File types share bits (eg S_IFLNK = S_IFREG | S_IFCHR) so the predicates must compare all the type bits
  it 'distinguishes every file type' do
    types = %i[S_IFIFO S_IFCHR S_IFDIR S_IFBLK S_IFREG S_IFLNK S_IFSOCK].to_h { |c| [c, FFI::Stat.const_get(c)] }
    predicates = { S_IFREG: :file?, S_IFDIR: :directory?, S_IFLNK: :symlink? }
    types.each do |type_name, type|
      stat = FFI::Stat.new.fill(mode: type | 0o7777)
      expect(stat.file_type).must_equal(type, type_name.to_s)
      predicates.each do |pred_type, pred|
        expect(stat.public_send(pred)).must_equal(type_name == pred_type, "#{type_name}.#{pred}")
      end
      expect(stat.setuid?).must_equal(true, "#{type_name}.setuid?")
      expect(stat.setgid?).must_equal(true, "#{type_name}.setgid?")
      expect(stat.sticky?).must_equal(true, "#{type_name}.sticky?")
    end
  end

  it 'sets timestamps from ruby Time values' do
    increments = { atime: 11, mtime: 22, ctime: 33 }
    times = increments.transform_values { |inc| Time.at(Time.now.sec, 123456700 + inc, :nsec) }
    stat = FFI::Stat.file(mode: 0o777, size: 0, **times)
    times.each_pair do |sym, exp_time|
      expect(stat[sym]).must_be_kind_of(FFI::Stat::TimeSpec)
      expect(stat[sym].tv_sec).must_equal(exp_time.tv_sec)
      expect(stat[sym].tv_nsec).must_equal(exp_time.tv_nsec)
    end
  end

  it 'maps the stat struct same as File.stat' do
    stat = FFI::Stat.stat(__FILE__)
    rstat = File.stat(__FILE__)
    common_members = FFI::Stat.ffi_attr_readers.select { |m| rstat.respond_to?(m) }
    expect(common_members).wont_be_empty
    common_members.each do |m|
      expect(stat.public_send(m)).must_equal(rstat.public_send(m),"stat[:#{m}]")
    end
  end

  it 'can be filled from a File.stat' do
    rstat = File.stat(__FILE__)
    stat = FFI::Stat.new.fill(rstat)
    common_members = FFI::Stat.ffi_attr_readers.select { |m| rstat.respond_to?(m) }
    expect(common_members).wont_be_empty
    common_members.each do |m|
      expect(stat.public_send(m)).must_equal(rstat.public_send(m),"stat[:#{m}]")
    end
  end
end