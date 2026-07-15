module PoemsHelper
  def format_poem_text(text, truncate_at: nil)
    return '' if text.blank?
    result = text.strip
    result = result.truncate(truncate_at, separator: ' ') if truncate_at
    result = result.gsub(/\| /, '| <br />').html_safe
end
end
