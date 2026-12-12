# frozen_string_literal: true

require 'test_helper'

module Mojo
  class WrapperTest < Test
    RESULT = [] # rubocop:disable Style/MutableConstant

    test 'validates arguments independently of methods on the target' do
      target = Module.new do
        def self.validate_wrap_arguments
          :unrelated
        end
      end

      %i[wrap around].each do |operation|
        error = assert_raises(ArgumentError) { target.public_send(operation) }
        assert_equal 'method_name is missing', error.message

        error = assert_raises(ArgumentError) { target.public_send(operation, :foo) }
        assert_equal 'block is missing', error.message
      end
    end

    test 'accepts a block without calling predicate methods on it' do
      target = Class.new do
        def value = :original
      end

      callback = proc { :wrapped }
      def callback.nil? = true

      target.wrap :value, &callback

      assert_equal :wrapped, target.new.value
    end

    context 'classes' do
      setup do
        RESULT.clear

        (@class = Class.new).class_eval do
          class << self
            def foo
              RESULT << %i[class foo]
              'class.foo'
            end
          end

          def self.bar
            RESULT << %i[class bar]
            'class.bar'
          end

          def foo(arg)
            RESULT << [:class, :foo, arg]
            "class#foo(#{arg})"
          end

          def bar
            RESULT << %i[class bar]
            'class#bar'
          end
        end

        (@subclass = Class.new(@class)).class_eval do
          def foo(arg)
            RESULT << [:subclass, :foo, arg, :before]
            super
            RESULT << [:subclass, :foo, arg, :after]
            "subclass#foo(#{arg})"
          end
        end
      end

      test 'wrapping class instance methods' do
        @class.before(:foo) { RESULT << %i[class before] }
        @class.after(:foo, :bar) { RESULT << %i[class after] }

        instance = @class.new

        assert_equal 'class#foo(qux)', instance.foo(:qux)
        assert_equal 'class#bar', instance.bar

        assert_equal [
          %i[class before],
          %i[class foo qux],
          %i[class after],
          %i[class bar],
          %i[class after]
        ], RESULT
      end

      test 'wrapping class methods' do
        @class.eigenclass.before(:foo) { RESULT << %i[class before] }
        @class.eigenclass.after(:foo, :bar) { RESULT << %i[class after] }

        assert_equal 'class.foo', @class.foo
        assert_equal 'class.bar', @class.bar

        assert_equal [
          %i[class before],
          %i[class foo],
          %i[class after],
          %i[class bar],
          %i[class after]
        ], RESULT
      end

      test 'wrapping subclass instance methods' do
        @subclass.before(:foo) { RESULT << %i[subclass before] }
        @subclass.after(:foo) { RESULT << %i[subclass after] }

        assert_equal 'subclass#foo(quux)', @subclass.new.foo(:quux)
        assert_equal [
          %i[subclass before],
          %i[subclass foo quux before],
          %i[class foo quux],
          %i[subclass foo quux after],
          %i[subclass after]
        ], RESULT
      end

      test 'wrapping instance methods' do
        instance = @class.new
        other = @class.new

        instance.eigenclass.before(:foo) { RESULT << %i[instance before] }
        instance.eigenclass.after(:foo) { RESULT << %i[instance after] }

        assert_equal 'class#foo(instance)', instance.foo(:instance)
        assert_equal 'class#foo(other)', other.foo(:other)

        assert_equal [
          %i[instance before],
          %i[class foo instance],
          %i[instance after],
          %i[class foo other]
        ], RESULT
      end
    end

    context 'modules' do
      setup do
        RESULT.clear

        (@module = Module.new).module_eval do
          def bar
            RESULT << %i[module bar]
            foo :bar
          end

          module_function

          def foo(arg = nil)
            RESULT << [:module, :foo, arg].compact
            "module.foo(#{arg})"
          end
        end

        @class = Class.new
        @class.include @module
      end

      test 'wrapping module methods' do
        @module.before(:foo) { RESULT << %i[module before] }
        @module.after(:foo, :bar) { RESULT << %i[module after] }

        assert_equal 'module.foo()', @module.foo

        assert_raises NoMethodError do
          @module.bar
        end

        instance = @class.new

        assert_equal 'module.foo(bar)', instance.bar
        assert_raises NoMethodError do
          instance.foo
        end

        assert_equal [
          %i[module before],
          %i[module foo],
          %i[module after],
          %i[module bar],
          %i[module before],
          %i[module foo bar],
          %i[module after],
          %i[module after]
        ], RESULT
      end
    end

    context 'main' do
      setup do
        RESULT.clear

        (@module = Module.new).module_eval do
          def foo(arg)
            RESULT << [:module, :foo, arg]
            "module.foo(#{arg})"
          end
        end
      end

      test 'wrapping main methods' do
        (main = TOPLEVEL_BINDING.eval('self')).extend @module
        main.eigenclass.before(:foo) { RESULT << %i[main before] }
        main.eigenclass.after(:foo) { RESULT << %i[main after] }

        assert_equal 'module.foo(qux)', main.foo(:qux)

        assert_equal [
          %i[main before],
          %i[module foo qux],
          %i[main after]
        ], RESULT
      end
    end
  end
end
