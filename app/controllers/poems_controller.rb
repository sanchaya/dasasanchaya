class PoemsController < ApplicationController

  def index
    params[:start_letter] = params[:start_letter] ? params[:start_letter] : "ಅ"
    @poems = Poem.includes(:author).start_letter(params[:start_letter]).paginate(:page => params[:page], :per_page => 15)
    @poem_concordances = Poem.concordance_list

    # Set SEO meta tags for index page
    set_meta_tags(
      title:       "#{params[:start_letter]} ಪದಗಳಿಗಾಗಿ ಪ್ರಾಚೀನ ಪದ್ಯಗಳು - ಪ್ರಾಚೀನ ಕನ್ನಡ ಸಾಹಿತ್ಯ",
      description: "#{params[:start_letter]} ಅಕ್ಷರದಿಂದ ಪ್ರಾರಂಭವಾಗುವ ಪ್ರಾಚೀನ ಪದ್ಯಗಳು. ಪ್ರಾಚೀನ ಕನ್ನಡ ಸಾಹಿತ್ಯ ಸಂಗ್ರಹದಲ್ಲಿ ಪ್ರಾಚೀನ ಪದ್ಯಗಳನ್ನು ಅಕ್ಷರಾನುಕ್ರಮವಾಗಿ ವೀಕ್ಷಿಸಿ.",
      keywords:    "#{params[:start_letter]}, ಪ್ರಾಚೀನ ಪದ್ಯ, ಪ್ರಾಚೀನ ಕನ್ನಡ, ಪ್ರಾಚೀನ ಕನ್ನಡ ಸಾಹಿತ್ಯ, ಪ್ರಾಚೀನ ಕವಿಗಳು"
    )

    if params[:lazy]
      render partial: 'poems/poem_items', layout: false
      return
    end
    respond_to do |format|
      format.html
      format.js
    end
  end

  def show
    @poem = Poem.includes(:author, :book).find(params[:id])

    # Generate SEO-friendly slug if not present
    if params[:slug].blank? || params[:slug] != "poem-#{@poem.id}"
      redirect_to poem_with_slug_url(id: @poem.id, slug: "poem-#{@poem.id}", locale: 'en', status: :moved_permanently) and return
    end

    # Set SEO meta tags for individual poem page
    poem_text = @poem.poem_text.to_s.truncate(160, separator: ' ')
    set_meta_tags(
      title:       "#{@poem.author.name} - ಪ್ರಾಚೀನ ಪದ #{@poem.id} - ಪ್ರಾಚೀನ ಕನ್ನಡ ಸಾಹಿತ್ಯ",
      description: "ಪ್ರಾಚೀನ ಪದ #{@poem.id} - #{@poem.author.name} ರವರ ಪ್ರಾಚೀನ ಪದ್ಯ: #{poem_text}",
      keywords:    "#{@poem.author.name}, ಪ್ರಾಚೀನ ಪದ, ಪ್ರಾಚೀನ ಕನ್ನಡ ಸಾಹಿತ್ಯ, ಪ್ರಾಚೀನ ಪದ್ಯ, ಪ್ರಾಚೀನ ಕವಿ"
    )
  end

  def search
    poem = params[:poem].squish
    author = params[:author]
    search_type = params[:search_type]
    @poems, @poems_count, @authors_count, @total_count = KeyWord.search_poem_word(poem, author, search_type)
    @poems = @poems.paginate(:page => params[:page], :per_page => 15)
    @poem_concordances = Poem.concordance_list

    # Set SEO meta tags for search results
    set_meta_tags(
      title:       "#{poem} - ಪ್ರಾಚೀನ ಪದ ಹುಡುಕಾಟ ಫಲಿತಾಂಶಗಳು - ಪ್ರಾಚೀನ ಕನ್ನಡ ಸಾಹಿತ್ಯ",
      description: "#{poem} ಪದಕ್ಕಾಗಿ ಪ್ರಾಚೀನ ಪದ್ಯ ಹುಡುಕಾಟ ಫಲಿತಾಂಶಗಳು. ಪ್ರಾಚೀನ ಕನ್ನಡ ಸಾಹಿತ್ಯದಲ್ಲಿ ಪ್ರಾಚೀನ ಪದ್ಯಗಳನ್ನು ಹುಡುಕಿ.",
      keywords:    "#{poem}, ಪ್ರಾಚೀನ ಪದ ಹುಡುಕಾಟ, ಪ್ರಾಚೀನ ಕನ್ನಡ ಸಾಹಿತ್ಯ, ಪ್ರಾಚೀನ ಪದ್ಯ, ಪ್ರಾಚೀನ ಕವಿಗಳು"
    )

    if params[:lazy]
      render partial: 'poems/search_items', layout: false
      return
    end
  end

  def autocomplete
    query = params[:q]
    words = KeyWord.where("word like ?", "#{query}%").pluck(:word).uniq.first(20)
    render json: words
  end

end
