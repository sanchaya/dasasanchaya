class AuthorsController < ApplicationController
  def index
    params[:start_letter] = params[:start_letter] ? params[:start_letter] : "ಅ"
    @authors = Author.includes(:poems).start_letter(params[:start_letter]).paginate(:page => params[:page], :per_page => 15)
    @author_concordances = Author.concordance_list

    # Set SEO meta tags for index page
    set_meta_tags(
      title:       "#{params[:start_letter]} ಪದಗಳಿಗಾಗಿ ಪ್ರಾಚೀನ ಕವಿಗಳು - ಪ್ರಾಚೀನ ಕನ್ನಡ ಸಾಹಿತ್ಯ",
      description: "#{params[:start_letter]} ಅಕ್ಷರದಿಂದ ಪ್ರಾರಂಭವಾಗುವ ಪ್ರಾಚೀನ ಕವಿಗಳ ಪಟ್ಟಿ. ಪ್ರಾಚೀನ ಕನ್ನಡ ಸಾಹಿತ್ಯದಲ್ಲಿ ಪ್ರಾಚೀನ ಕವಿಗಳನ್ನು ಅಕ್ಷರಾನುಕ್ರಮವಾಗಿ ವೀಕ್ಷಿಸಿ.",
      keywords:    "#{params[:start_letter]}, ಪ್ರಾಚೀನ ಕವಿ, ಪ್ರಾಚೀನ ಕನ್ನಡ ಸಾಹಿತ್ಯ, ಪ್ರಾಚೀನ ಪದ್ಯ, ಪ್ರಾಚೀನ ಪದ"
    )

    if params[:lazy]
      render partial: 'authors/author_items', layout: false
      return
    end
    respond_to do |format|
      format.html
      format.js
    end
  end

  def show
    @author = Author.includes(:poems).find(params[:id])

    # Generate SEO-friendly slug if not present
    if params[:slug].blank? || params[:slug] != "author-#{@author.id}"
      redirect_to author_with_slug_url(id: @author.id, slug: "author-#{@author.id}", locale: 'en', status: :moved_permanently) and return
    end

    params[:start_letter] = params[:start_letter] ? params[:start_letter] : nil
    poems_scope = @author.poems.includes(:book)
    poems_scope = poems_scope.start_letter(params[:start_letter]) if params[:start_letter]
    @poems = poems_scope.paginate(:page => params[:page], :per_page => 15)
    @poem_concordances = @author.poem_concordance_list

    # Set SEO meta tags for individual author page
    author_info = @author.parsed_information.map { |info| "#{info[:key]}: #{info[:value]}" }.join(", ")
    set_meta_tags(
      title:       "#{@author.name} - ಪ್ರಾಚೀನ ಕವಿ - ಪ್ರಾಚೀನ ಕನ್ನಡ ಸಾಹಿತ್ಯ",
      description: "ಪ್ರಾಚೀನ ಕವಿ #{@author.name} ರವರ ಪ್ರಾಚೀನ ಪದ್ಯಗಳು ಮತ್ತು ಅವರ ಬಗ್ಗೆ: #{author_info}",
      keywords:    "#{@author.name}, ಪ್ರಾಚೀನ ಕವಿ, ಪ್ರಾಚೀನ ಕನ್ನಡ ಸಾಹಿತ್ಯ, ಪ್ರಾಚೀನ ಪದ್ಯ, ಪ್ರಾಚೀನ ಪದ"
    )

    if params[:lazy]
      render partial: 'poems/poem_items', layout: false
      return
    end
  end
end
