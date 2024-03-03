# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

[
  [:aladdin, 'Aladdin', 'aladdin'],
  [:book_of_mormon, 'The Book of Mormon', 'thebookofmormon-newyork'],
  [:hadestown, 'Hadestown', 'hadestown-newyork'],
  [:mj, 'MJ: The Musical', 'mj-ny'],
  [:moulin_rouge, 'Moulin Rouge! The Musical', 'moulinrouge!themusical-newyork'],
  [:six, 'Six: The Musical', 'six-ny'],
  [:sweeney_todd, 'Sweeney Todd: The Demon Barber of Fleet Street', 'sweeney-todd-ny'],
  [:lion_king, 'The Lion King', 'the-lion-king'],
  [:spamalot, "Monty Python's Spamalot", 'montypythonsspamalot-newyork-2023Aug'],
  [:wicked, 'Wicked', 'wicked']
].each do |code, name, path|
  Show.create_with(name:, path:).find_or_create_by!(code:)
end

if Rails.env.development?
  User.create_with(first_name: 'Mark', last_name: 'Pan', date_of_birth: 'March 31, 1993', zip_code: '10001',
                   password: '1111', confirmed_at: Time.current).find_or_create_by!(email: 'markpan@live.com')
end
