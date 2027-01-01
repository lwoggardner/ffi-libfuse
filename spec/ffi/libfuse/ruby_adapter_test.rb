# frozen_string_literal: true

require_relative '../../spec_helper'
require_relative '../../../lib/ffi/libfuse'

describe 'Adapter::Ruby' do
  let(:fs_class) do
    Class.new do
      include FFI::Libfuse::Adapter::Ruby

      attr_reader :received

      def setxattr(*args)
        @received = args
      end
    end
  end

  let(:fs) { fs_class.new }

  describe '#setxattr' do
    # The value is not NUL terminated, so memory after size bytes is not part of it
    def value_ptr(bytes)
      FFI::MemoryPointer.new(:char, bytes.bytesize).put_bytes(0, bytes)
    end

    it 'passes exactly size bytes when the value is followed by non-zero bytes' do
      fs.setxattr('/file', 'user.test', value_ptr("updated\xF6\xB6\xE3\x7F".b), 7, 0)
      expect(fs.received).must_equal(['/file', 'user.test', 'updated', 0])
      expect(fs.received[2].encoding).must_equal(Encoding::BINARY)
    end

    it 'passes values containing NUL bytes' do
      fs.setxattr('/file', 'user.test', value_ptr("bin\0ary\xFF".b), 7, 0)
      expect(fs.received).must_equal(['/file', 'user.test', "bin\0ary".b, 0])
    end

    it 'passes an empty binary String for a zero size value' do
      fs.setxattr('/file', 'user.test', FFI::Pointer::NULL, 0, 0)
      expect(fs.received).must_equal(['/file', 'user.test', ''.b, 0])
      expect(fs.received[2].encoding).must_equal(Encoding::BINARY)
    end
  end
end
