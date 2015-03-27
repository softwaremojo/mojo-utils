# :nodoc:
module Mojo
  # :nodoc:
  module IRB
    # :nodoc:
    module Rails
      if Kernel.const_defined? 'Rails'
        def self.models
          Dir[File.join ::Rails.root, 'app', 'models', '*.rb'].map { |f|
            f.split('/').last.split('.').first.camelize.constantize
          }.tap { |klasses|
            klasses << PaperTrail::Version if Kernel.const_defined? 'PaperTrail::Version'
          }.select { |klass|
            klass.respond_to? :count
          }
        end

        def models
          if Kernel.const_defined? 'Hirb'
            puts Hirb::Helpers::AutoTable.render(Rails.models)
          else
            Rails.models.map(&:to_s)
          end
        end

        def records
          rec = Rails.models.map { |model| [model.to_s, model.unscoped.count] }
          if Kernel.const_defined? 'Hirb'
            puts Hirb::Helpers::AutoTable.render(rec)
          else
            rec
          end
        end

        alias_method :counts, :records

        models.each do |model|
          define_method(model.to_s.demodulize.underscore.pluralize) do
            all = model.all
            key = model.primary_key
            key = [:ancestor_id, :descendant_id] if key.nil? && model.column_names.include?('ancestor_id')
            key ? all.order(key) : all
          end
        end

        def formatted_routes
          ActionDispatch::Routing::RoutesInspector.new(
            ::Rails.application.routes.routes
          ).format(
            ActionDispatch::Routing::ConsoleFormatter.new
          ).split("\n")
        end

        def route(filter = nil)
          ::Rails.application.reload_routes!
          fr = formatted_routes
          fr.select! { |r| r.match(filter) } if filter
          puts fr
        end
      end
    end
  end
end

extend Mojo::IRB::Rails if defined? Rails
