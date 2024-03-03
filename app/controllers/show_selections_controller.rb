class ShowSelectionsController < ApplicationController
  def create
    @show_selection = authorize ShowSelection.find_or_initialize_by(show_selection_params)

    if selected?
      if @show_selection.save
        redirect_to current_user
      else
        redirect_to current_user, alert: 'Show selection not saved.', status: :unprocessable_entity
      end
    else
      @show_selection.destroy!
      redirect_to current_user
    end
  end

  private

  def selected?
    params.dig(:show_selection, :selected) == '1'
  end

  def show_selection_params
    params.require(:show_selection).except(:selected).permit(:show_id, :user_id)
  end
end
