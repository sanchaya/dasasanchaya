# frozen_string_literal: true

module SeoHelper
  DEFAULT_TITLE       = "ಕನ್ನಡ ಪ್ರಾಚೀನ ಸಾಹಿತ್ಯ - ಪ್ರಾಚೀನ ಕನ್ನಡ ಗ್ರಂಥಗಳು, ಕವಿಗಳು ಮತ್ತು ಕನ್ನಡ ಪುರಾವಾಗಳ ಸಂಚಯ"
  DEFAULT_DESCRIPTION = "ಕನ್ನಡ ಪ್ರಾಚೀನ ಸಾಹಿತ್ಯ ಸಂಗ್ರಹ ನಿಮಗೆ 50,000ಕ್ಕೂ ಹೆಚ್ಚು ಪ್ರಾಚೀನ ಪದ್ಯಗಳು ಮತ್ತು 1,000ಕ್ಕೂ ಹೆಚ್ಚು ಪ್ರಾಚೀನ ಕವಿಗಳನ್ನು ಒಳಗೊಂಡಿರುವ ಉಚಿತ ಮುಕ್ತ ಆಧಾರ ಸಂಶೋಧನಾ ವೇದಿಕೆಯಾಗಿದೆ"
  DEFAULT_KEYWORDS    = "ಪ್ರಾಚೀನ, ಕನ್ನಡ ಸಾಹಿತ್ಯ, ಪ್ರಾಚೀನ ಕನ್ನಡ, ಪದ್ಯ, ಕವಿಗಳು, ಪುರಾವಾಗಳು, ಶಾಸ್ತ್ರೀಯ, ಪ್ರಾಚೀನ ಸಾಹಿತ್ಯಕಾರರು"
  SITE_NAME           = "ಪ್ರಾಚೀನ ಕನ್ನಡ ಸಾಹಿತ್ಯ ಸಂಗ್ರಹ"
  SITE_URL            = "https://prachina-institute.org"

  def set_meta_tags(options = {})
    @meta_tags = {
      title:       options[:title]       || DEFAULT_TITLE,
      description: options[:description] || DEFAULT_DESCRIPTION,
      keywords:    options[:keywords]    || DEFAULT_KEYWORDS,
      canonical:   options[:canonical]   || request.original_url,
      image:       options[:image]       || "#{SITE_URL}/og-image.png"
    }
  end

  def meta_tags
    @meta_tags ||= {
      title:       DEFAULT_TITLE,
      description: DEFAULT_DESCRIPTION,
      keywords:    DEFAULT_KEYWORDS,
      canonical:   request.original_url,
      image:       "#{SITE_URL}/og-image.png"
    }
  end

  def page_title
    meta_tags[:title]
  end

  def page_description
    meta_tags[:description]
  end

  def page_keywords
    meta_tags[:keywords]
  end

  def page_canonical
    meta_tags[:canonical]
  end

  def page_og
    {
      title:       page_title,
      description: page_description,
      url:         page_canonical,
      site_name:   SITE_NAME,
      locale:      I18n.locale == :en ? "en_US" : "kn_IN",
      type:        "website",
      image:       page_og_image,
      width:       1200,
      height:      630,
      alt:         page_title
    }
  end

  def page_og_image
    meta_tags[:image]
  end

  def page_twitter
    {
      card:        "summary",
      title:       page_title,
      description: page_description,
      site:        "@prachina_institute",
      image:       page_og_image
    }
  end

  def page_structure_data
    {
      "@context": "https://schema.org",
      "@type": "WebSite",
      "name": SITE_NAME,
      "url": SITE_URL,
      "potentialAction": {
        "@type": "SearchAction",
        "target": {
          "@type": "EntryPoint",
          "urlTemplate": "#{SITE_URL}/poems/search?q={search_term_string}"
        },
        "query-input": "required name=search_term_string"
      },
      "inLanguage": ["kn", "en"]
    }
  end

  def page_breadcrumb_structure_data
    if params[:controller] == 'home'
      []
    else
      [
        {
          "@type": "ListItem",
          "position": 1,
          "name": "ಮುಖಪುಟ",
          "item": SITE_URL
        },
        {
          "@type": "ListItem",
          "position": 2,
          "name": page_title.split(' - ').first,
          "item": page_canonical
        }
      ]
    end
  end

  def hreflang_url(locale)
    base = request.original_url.split('?').first
    preserved = {}
    preserved[:start_letter] = params[:start_letter] if params[:start_letter].present?
    preserved[:page]          = params[:page]          if params[:page].present?
    preserved[:q]             = params[:q]             if params[:q].present?

    if I18n.locale.to_s != locale.to_s
      preserved[:locale] = locale
    end

    if preserved.any?
      "#{base}?#{preserved.to_query}"
    else
      base
    end
  end
end