class SitemapController < ApplicationController
  layout false

  def index
    @urls = []

    # Static pages
    @urls << { loc: root_url, lastmod: Date.today, changefreq: 'daily', priority: '1.0' }
    
    # Poem index pages (alphabet navigation)
    ('A'..'Z').each do |letter|
      @urls << { loc: poems_by_letter_url(start_letter: letter, locale: 'en'), lastmod: Date.today, changefreq: 'weekly', priority: '0.8' }
    end

    # Author index pages (alphabet navigation)
    ('A'..'Z').each do |letter|
      @urls << { loc: authors_by_letter_url(start_letter: letter, locale: 'en'), lastmod: Date.today, changefreq: 'weekly', priority: '0.8' }
    end

    # Individual poem pages (batched for memory efficiency)
    Poem.pluck(:id, :updated_at).each do |id, updated_at|
      @urls << { loc: poem_with_slug_url(id: id, slug: "poem-#{id}", locale: 'en'), lastmod: updated_at || Date.today, changefreq: 'monthly', priority: '0.6' }
    end

    # Individual author pages (batched for memory efficiency)
    Author.pluck(:id, :updated_at).each do |id, updated_at|
      @urls << { loc: author_with_slug_url(id: id, slug: "author-#{id}", locale: 'en'), lastmod: updated_at || Date.today, changefreq: 'monthly', priority: '0.6' }
    end

    respond_to do |format|
      format.xml
    end
  end
end