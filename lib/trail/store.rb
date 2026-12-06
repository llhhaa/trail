module Trail
  class Store
    attr_reader :home

    def initialize(home: Trail.home, renderer: Renderer.new, deploy_path: Trail.deploy_path)
      @home = home
      @renderer = renderer
      @deploy_path = deploy_path
    end

    def path
      File.join(home, "trail.json")
    end

    def html_path
      File.join(home, "trail.html")
    end

    def read
      return Board.new unless File.exist?(path)

      Board.from_h(JSON.parse(File.read(path)))
    rescue JSON::ParserError => e
      raise Error, "#{path} is not valid JSON (#{e.message}); restore it from #{backup_path}"
    rescue KeyError, TypeError => e
      raise Error, "#{path} is malformed (#{e.message}); restore it from #{backup_path}"
    end

    def transaction
      with_lock do
        board = read
        result = yield board
        write(board)
        write_html(board)
        result
      end
    end

    def render
      with_lock { write_html(read) }
      html_path
    end

    private

    attr_reader :renderer

    def deploy(html)
      return unless @deploy_path

      dir = File.dirname(@deploy_path)
      raise Error, "TRAIL_DEPLOY directory does not exist: #{dir}" unless File.directory?(dir)

      atomic_write(@deploy_path, html)
    end

    def backup_path
      "#{path}.bak"
    end

    def with_lock
      FileUtils.mkdir_p(home)
      File.open(File.join(home, ".trail.lock"), File::RDWR | File::CREAT, 0o644) do |lock|
        lock.flock(File::LOCK_EX)
        yield
      end
    end

    def write(board)
      content = "#{JSON.pretty_generate(board.to_h)}\n"
      if File.exist?(path)
        return if File.read(path) == content

        FileUtils.cp(path, backup_path)
      end
      atomic_write(path, content)
    end

    def write_html(board)
      html = renderer.call(board)
      atomic_write(html_path, html)
      deploy(html)
    end

    def atomic_write(target, content)
      tmp = "#{target}.#{Process.pid}.tmp"
      File.write(tmp, content)
      File.rename(tmp, target)
    ensure
      FileUtils.rm_f(tmp)
    end
  end
end
