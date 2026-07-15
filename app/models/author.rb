class Author < ActiveRecord::Base
  default_scope { order('name') }
  has_many :poems, dependent: :destroy
  scope :start_letter, lambda { |letter| where("CAST(name AS CHAR) LIKE ?", "#{letter}%") }

  def self.concordance_list
    concordance = Concord.find_by_concord_code(self.to_s.downcase)
    concordance ? concordance.list_all : Concord.where("id = 00")
  end

  def parsed_information
    return [] if information.blank?
    information.split("\n").map do |line|
      line = line.strip
      next if line.blank?
      if line.include?(' : ')
        parts = line.split(' : ', 2)
        { key: parts[0].strip, value: parts[1].strip }
      elsif line.include?(':')
        parts = line.split(':', 2)
        { key: parts[0].strip, value: parts[1].strip }
      else
        { key: line, value: '' }
      end
    end.compact
  end

  def poem_concordance_list
    poems.select(:poem_text).map { |p| p.poem_text.strip[0] }
         .group_by { |ch| ch }
         .map { |letter, group| OpenStruct.new(name: letter, count: group.size) }
         .sort_by { |o| o.name }
  end
end
