module Hju
  module Table
    def self.render(headers, rows)
      lines = [headers, *rows]
      widths = lines.transpose.map { |column| column.map(&:length).max }
      row_format = widths.map { |width| "%-#{width}s" }.join("  ")
      lines.map { |cells| format(row_format, *cells).rstrip }.join("\n")
    end
  end
end
