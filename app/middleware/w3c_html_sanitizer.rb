class W3cHtmlSanitizer
  def initialize(app)
    @app = app
  end

  def call(env)
    status, headers, response = @app.call(env)

    if headers["Content-Type"]&.include?("text/html") && !env["PATH_INFO"].start_with?("/admin")
      body = +""
      response.each { |part| body << part }
      response.close if response.respond_to?(:close)

      cleaned = body.gsub(/(<input[^>]*type="hidden"[^>]*)\s+autocomplete="off"/i, '\1')
      headers["Content-Length"] = cleaned.bytesize.to_s
      return [status, headers, [cleaned]]
    end

    [status, headers, response]
  end
end
