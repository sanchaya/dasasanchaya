class AuthorsController < ApplicationController
  def index
    params[:start_letter] = params[:start_letter] ? params[:start_letter] : "ಅ"
    @authors = Author.includes(:poems).start_letter(params[:start_letter]).paginate(:page => params[:page], :per_page => 15)
    @author_concordances = Author.concordance_list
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
    @author = Author.find(params[:id])
    params[:start_letter] = params[:start_letter] ? params[:start_letter] : nil
    poems_scope = @author.poems.includes(:book)
    poems_scope = poems_scope.start_letter(params[:start_letter]) if params[:start_letter]
    @poems = poems_scope.paginate(:page => params[:page], :per_page => 15)
    @poem_concordances = @author.poem_concordance_list
    if params[:lazy]
      render partial: 'poems/poem_items', layout: false
      return
    end
  end
end
