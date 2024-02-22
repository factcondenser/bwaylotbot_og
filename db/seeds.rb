# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

{
  aladdin: 'Aladdin',
  book_of_mormon: 'The Book of Mormon',
  hadestown: 'Hadestown',
  mj: 'MJ: The Musical',
  moulin_rouge: 'Moulin Rouge! The Musical',
  six: 'Six: The Musical',
  sweeney_todd: 'Sweeney Todd: The Demon Barber of Fleet Street',
  lion_king: 'The Lion King',
  spamalot: "Monty Python's Spamalot",
  wicked: 'Wicked'
}.each do |code, name|
  Show.create_with(name:).find_or_create_by!(code:)
end
