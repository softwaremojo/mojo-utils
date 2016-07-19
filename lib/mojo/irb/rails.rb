if defined? ::Rails
  require_relative 'rails/sql'

  # :nodoc:
  module Mojo
    # :nodoc:
    module IRB
      # :nodoc:
      module Rails
        def self.models
          ::Rails.application.eager_load!

          extras = [PaperTrail::VersionAssociation] rescue []

          ActiveRecord::Base.descendants
            .select(&:table_exists?)
            .reject(&:abstract_class)
            .sort_by(&:to_s)
            .delete_if { |klass| extras.include? klass }
            .map { |klass| [klass] + klass.descendants }
            .select { |klasses| klasses.first.superclass == ActiveRecord::Base }
            .tap { |klasses| klasses << extras }
            .flatten
        end

        def models
          if defined? Hirb
            puts Hirb::Helpers::UnicodeTable.render(Rails.models, headers: false)
          else
            Rails.models.map(&:to_s)
          end
        end

        def records
          rec = SQL.with_quiet_logger do
            Rails.models.map do |model|
              [(model.superclass == ActiveRecord::Base ? model.to_s : " - #{model}"), model.unscoped.count]
            end
          end

          if defined? Hirb
            puts Hirb::Helpers::UnicodeTable.render(rec, headers: false)
          else
            rec
          end
        end

        alias_method :counts, :records

        models.each do |model|
          define_method(model.to_s.demodulize.underscore.pluralize) do
            has_column = proc { |name| model.column_names.include? name.to_s }
            all = model.all
            key = model.primary_key
            key = :created_at if key && model.column_types[key].class.to_s[/Uuid$/] && has_column[:created_at]
            key = [:ancestor_id, :descendant_id] if key.nil? && has_column[:ancestor_id]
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

        def with_quiet_logger(&block)
          SQL.with_quiet_logger &block
        end

        def sql(str = '')
          SQL.sql str
        end

        def show(table)
          SQL.describe_table(table)
          SQL.describe_indices(table)
        end
      end
    end
  end

  extend Mojo::IRB::Rails
end
