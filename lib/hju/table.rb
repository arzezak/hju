module Hju
  module Table
    def self.render(headers, rows)
      lines = [headers, *rows]
      widths = headers.each_index.map { |column| lines.map { |cells| cells[column].length }.max }

      lines.map { |cells| cells.zip(widths).map { |cell, width| cell.ljust(width) }.join("  ").rstrip }.join("\n")
    end
  end
end
