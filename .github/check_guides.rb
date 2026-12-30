# frozen_string_literal: true

require 'pathname'

guides = %w[README.md README.ja.md README.ko.md README.zh-CN.md README.zh-TW.md]
%w[. profile].each do |directory|
  guides.each do |name|
    guide = Pathname(directory).join(name)
    text = guide.read(encoding: 'UTF-8')
    links = text.scan(/(?:\]\(|(?:href|src)=["'])([^"')\s]+)/).flatten
    files = links.filter_map do |link|
      path = link.split(/[?#]/).first
      next if path.nil? || path.empty?

      # Organization profile links use absolute URLs so they also work on the org page.
      target = case path
               when 'https://github.com/JogBridge'
                 Pathname('profile/README.md')
               when %r{\Ahttps://github\.com/JogBridge/\.github/blob/main/(.+)}
                 Pathname(Regexp.last_match(1))
               when %r{\Ahttps://raw\.githubusercontent\.com/JogBridge/\.github/main/(.+)}
                 Pathname(Regexp.last_match(1))
               when %r{\A\w+://}
                 next
               else
                 guide.dirname.join(path)
               end
      abort "Broken local link in #{guide}: #{path}" unless target.file?
      target.cleanpath
    end
    (guides - [name]).each do |other|
      abort "#{guide} needs a link to #{other}" unless files.include?(guide.dirname.join(other).cleanpath)
    end
  end
end
puts 'Checked the organization and profile guides.'
