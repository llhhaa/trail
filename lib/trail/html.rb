module Trail
  module Html
    ESCAPES = { "&" => "&amp;", "<" => "&lt;", ">" => "&gt;", '"' => "&quot;", "'" => "&#39;" }.freeze

    private

    def h(value)
      value.to_s.gsub(/[&<>"']/, ESCAPES)
    end

    def say(key)
      Labels.for(key).map { |skin, text| %(<span class="say say--#{h(skin)}">#{h(text)}</span>) }.join
    end

    def breakable(value)
      h(value).gsub(%r{(?<=[a-z])(?=[A-Z])|(?<=\w)(?=[/.]\w)|(?<=_)(?=\w)}, "<wbr>")
    end

    def relative_time(timestamp)
      %(<time datetime="#{h(timestamp)}" data-relative>#{h(timestamp.to_s[0, 10])}</time>)
    end
  end
end
