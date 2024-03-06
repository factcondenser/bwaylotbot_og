# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

Show.insert_all( # rubocop:disable Rails/SkipsModelValidations # Okay to do this in seeds.rb.
  [
    {code: :aladdin, name: 'Aladdin', path: 'aladdin'},
    {code: :book_of_mormon, name: 'The Book of Mormon', path: 'thebookofmormon-newyork'},
    {code: :hadestown, name: 'Hadestown', path: 'hadestown-newyork'},
    {code: :mj, name: 'MJ: The Musical', path: 'mj-ny'},
    {code: :moulin_rouge, name: 'Moulin Rouge! The Musical', path: 'moulinrouge!themusical-newyork'},
    {code: :six, name: 'Six: The Musical', path: 'six-ny'},
    {code: :sweeney_todd, name: 'Sweeney Todd: The Demon Barber of Fleet Street', path: 'sweeney-todd-ny'},
    {code: :lion_king, name: 'The Lion King', path: 'the-lion-king'},
    {code: :spamalot, name: "Monty Python's Spamalot", path: 'montypythonsspamalot-newyork-2023Aug'},
    {code: :wicked, name: 'Wicked', path: 'wicked'}
  ]
)

if Rails.env.development?
  user = User.create_with(first_name: 'Mark', last_name: 'Pan', date_of_birth: 'March 31, 1993', zip_code: '10001',
                          password: ENV['ADMIN_PASSWORD'], confirmed_at: Time.current)
             .find_or_create_by!(email: ENV['ADMIN_EMAIL'])

  LuckySeatAccount.create_with(email: ENV['LUCKY_SEAT_EMAIL'], password: ENV['LUCKY_SEAT_PASSWORD'])
                  .find_or_create_by!(user_id: user.id)

  ShowSelection.insert_all( # rubocop:disable Rails/SkipsModelValidations # Okay to do this in seeds.rb.
    Show.pluck(:id).map do |show_id|
      {show_id:, user_id: user.id}
    end
  )
end
