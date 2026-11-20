module Trail
  module Html
    ESCAPES = { "&" => "&amp;", "<" => "&lt;", ">" => "&gt;", '"' => "&quot;", "'" => "&#39;" }.freeze

    private

    def h(value)
      value.to_s.gsub(/[&<>"']/, ESCAPES)
    end

    def relative_time(timestamp)
      %(<time datetime="#{h(timestamp)}" data-relative>#{h(timestamp.to_s[0, 10])}</time>)
    end
  end
end
