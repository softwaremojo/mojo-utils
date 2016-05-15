if defined? ::Rails
  # :nodoc:
  module Mojo
    # :nodoc:
    module IRB
      # :nodoc:
      module Rails
        # :nodoc:
        class SQL
          class << self
            def with_quiet_logger(&block)
              return_value = nil

              ActiveRecord::Base.logger.level.tap do |level|
                ActiveRecord::Base.logger.level = Logger::FATAL
                return_value = block.call
                ActiveRecord::Base.logger.level = level
              end

              return_value
            end

            def sql(str = '')
              res = ActiveRecord::Base.connection.execute(str)
              res.entries.any? ? res.entries : res
            end

            def describe_table(table)
              render_or_return describe_table_hash(table)
            end

            def describe_indices(table)
              render_or_return describe_indices_hash(table)
            end

            def describe_table_hash(table)
              with_quiet_logger do
                sql <<-SQL.strip_heredoc
                  SELECT
                    f.attname AS name,
                    f.attnum,
                    f.attnotnull AS notnull,
                    pg_catalog.format_type(f.atttypid, f.atttypmod) AS type,
                    CASE
                      WHEN p.contype = 'p' THEN 't'
                      ELSE 'f'
                    END AS primarykey,
                    CASE
                      WHEN p.contype = 'u' THEN 't'
                      ELSE 'f'
                    END AS uniquekey,
                    CASE
                      WHEN p.contype = 'f' THEN g.relname
                    END AS foreignkey,
                    CASE
                      WHEN p.contype = 'f' THEN p.confkey
                    END AS foreignkey_fieldnum,
                    CASE
                      WHEN p.contype = 'f' THEN g.relname
                    END AS foreignkey,
                    CASE
                      WHEN p.contype = 'f' THEN p.conkey
                    END AS foreignkey_connnum,
                    CASE
                      WHEN f.atthasdef = 't' THEN d.adsrc
                    END AS default
                  FROM pg_attribute f
                    JOIN pg_class c ON c.oid = f.attrelid
                    JOIN pg_type t ON t.oid = f.atttypid
                    LEFT JOIN pg_attrdef d ON d.adrelid = c.oid AND d.adnum = f.attnum
                    LEFT JOIN pg_namespace n ON n.oid = c.relnamespace
                    LEFT JOIN pg_constraint p ON p.conrelid = c.oid AND f.attnum = ANY (p.conkey)
                    LEFT JOIN pg_class AS g ON p.confrelid = g.oid
                  WHERE c.relkind = 'r'::char
                    AND n.nspname = 'public'
                    AND c.relname = '#{table}'
                    AND f.attnum > 0
                  ORDER BY f.attnum
                SQL
              end
            end

            def describe_indices_hash(table)
              with_quiet_logger do
                sql <<-SQL.strip_heredoc
                  SELECT
                    t.relname AS table_name,
                    i.relname AS index_name,
                    array_to_string(array_agg(a.attname), ', ') AS column_names
                  FROM
                    pg_class t,
                    pg_class i,
                    pg_index ix,
                    pg_attribute a
                  WHERE
                    t.oid = ix.indrelid
                    AND i.oid = ix.indexrelid
                    AND a.attrelid = t.oid
                    AND a.attnum = ANY(ix.indkey)
                    AND t.relkind = 'r'
                    AND t.relname = '#{table}'
                  GROUP BY
                    t.relname,
                    i.relname
                  ORDER BY
                    t.relname,
                    i.relname
                SQL
              end
            end

            private

            def render_or_return(res)
              if defined? Hirb
                puts Hirb::Helpers::UnicodeTable.render(res, fields: res.first.keys, description: false)
              else
                res
              end
            end
          end
        end
      end
    end
  end
end
