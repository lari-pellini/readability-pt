# frozen_string_literal: true

require "cgi"

module ReadabilityPT
  # Best-effort extraction for blog posts, not a full Markdown or HTML parser.
  module Input
    module_function

    def prose(text, format)
      return text if format == "txt"

      text = markdown(text) if format == "md"
      html(text)
    end

    def markdown(text)
      fence = nil
      text.each_line.map do |line|
        if fence
          fence = nil if line.match?(fence)
          next "\n"
        end
        if (marker = line[/\A {0,3}((?:~{3,}|`{3,}))/, 1])
          fence = /\A {0,3}#{Regexp.escape(marker[0])}{#{marker.length},}\s*\z/
          next "\n"
        end
        next "\n" if line.match?(/\A {0,3}\[[^\]]+\]:\s/)

        line.sub(/\A {0,3}\#{1,6}[ \t]+(.*)$/, "\n\n\\1\n\n")
            .sub(/\A {0,3}(?:>|[-+*]|\d+\.)[ \t]+/, "")
            .gsub(/`[^`]*`|<https?:\/\/[^>]+>/, " ")
            .gsub(/(!?)\[([^\]]*)\](?:\((?:[^()]|\([^()]*\))*\)|\[[^\]]*\])/) { $1.empty? ? $2 : "" }
            .delete("*_~")
      end.join
    end

    def html(text)
      visible = text.gsub(/<!--.*?-->/m, "")
                    .gsub(%r{<(script|style|head|pre|code)\b[^>]*>.*?</\1\s*>}im, " ")
                    .gsub(%r{</?(?:p|div|h[1-6]|li|br|blockquote|section|article)\b[^>]*>}i, "\n\n")
                    .gsub(%r{</?[a-z!][^>]*>}i, "")
                    .gsub(/&nbsp;/i, " ")
      CGI.unescapeHTML(visible)
    end
  end
end
