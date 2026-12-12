# frozen_string_literal: true

require 'unicode/display_width'

module Mojo
  module Console
    # Prints database records as a table. It replaced the hirber gem, which
    # did far more than this one job and tripped Ruby's warnings when loaded.
    #
    # The output is a Markdown table, so it can be pasted into an issue or a
    # pull request as is. Cells are measured by display width, so CJK text and
    # emoji keep the columns aligned. Control characters are escaped so a value
    # can't break the layout or send codes to the terminal.
    module Tables
      # +records+ can be models, a relation, SQL result rows or hashes. The
      # columns come from +fields+, or else from the first row. Returns nil so
      # the REPL doesn't echo the records again after the table.
      def table(records, fields: nil)
        rows = records.map do |record|
          attributes = record.is_a?(Hash) ? record : record.attributes
          attributes.transform_keys(&:to_s)
        end

        return puts 'No records.' if rows.empty?

        columns = fields ? fields.map(&:to_s) : rows.first.keys
        return puts 'No columns.' if columns.empty?

        cells = rows.map { |row| columns.map { |column| table_cell(row[column]) } }
        print_table columns.map { |column| table_cell(column) }, cells
        nil
      end

      private

      def table_cell(value)
        value.to_s.gsub(/[[:cntrl:]]/) { |character| character.dump[1...-1] }
      end

      def print_table(headers, rows)
        widths = [headers, *rows].transpose.map do |column|
          column.map { |cell| Unicode::DisplayWidth.of(cell) }.max
        end

        puts table_line(headers, widths)
        puts "|#{widths.map { |width| '-' * (width + 2) }.join('|')}|"
        rows.each { |row| puts table_line(row, widths) }
      end

      def table_line(cells, widths)
        padded = cells.zip(widths).map do |cell, width|
          padding = width - Unicode::DisplayWidth.of(cell)
          cell + (' ' * padding)
        end

        "| #{padded.join(' | ')} |"
      end
    end
  end
end

Mojo.top_level.extend Mojo::Console::Tables
