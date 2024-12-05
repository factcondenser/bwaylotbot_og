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
    {code: :aladdin, name: 'Aladdin', path: 'aladdin', provider: :broadway_direct},
    {code: :back_to_the_future, name: 'Back to the Future: The Musical', path: nil, provider: :telecharge},
    {code: :blood_quilt, name: 'The Blood Quilt', path: nil, provider: :telecharge},
    {code: :book_of_mormon, name: 'The Book of Mormon', path: 'thebookofmormon-newyork', provider: :lucky_seat},
    {code: :cabaret, name: 'Cabaret at the Kit Kat Club', path: 'cabaretatthekitkatclub-newyork-2023Oct', provider: :lucky_seat},
    {code: :death_becomes_her, name: 'Death Becomes Her', path: 'dbh-nyc', provider: :broadway_direct},
    {code: :dnd, name: 'Dungeons & Dragons: The Twenty-Sided Tavern', path: nil, provider: :telecharge},
    {code: :drag, name: 'Drag: The Musical', path: nil, provider: :telecharge},
    {code: :elf, name: 'Elf', path: 'elf-ny', provider: :broadway_direct},
    {code: :empire, name: 'Empire: The Musical', path: nil, provider: :telecharge},
    {code: :gatsby, name: 'The Great Gatsby', path: nil, provider: :telecharge},
    {code: :gypsy, name: 'Gypsy', path: nil, provider: :telecharge},
    {code: :hadestown, name: 'Hadestown', path: 'hadestown-newyork', provider: :lucky_seat},
    {code: :hells_kitchen, name: "Hell's Kitchen", path: nil, provider: :telecharge},
    {code: :hills_of_california, name: 'The Hills of California', path: nil, provider: :telecharge},
    {code: :illinoise, name: 'Illinoise', path: 'illinoise-newyork-2024Apr', provider: :lucky_seat},
    {code: :job, name: 'Job', path: nil, provider: :telecharge},
    {code: :left_on_tenth, name: 'Left on Tenth', path: nil, provider: :telecharge},
    {code: :lion_king, name: 'The Lion King', path: 'the-lion-king', provider: :broadway_direct},
    {code: :little_shop_of_horrors, name: 'Little Shop of Horrors', path: nil, provider: :telecharge},
    {code: :mama_im_a_big_girl_now, name: "Mama I'm a Big Girl Now", path: nil, provider: :telecharge},
    {code: :maybe_happy_ending, name: 'Maybe Happy Ending', path: nil, provider: :telecharge},
    {code: :mcneal, name: 'McNEAL', path: nil, provider: :telecharge},
    {code: :mj, name: 'MJ: The Musical', path: 'mj-ny', provider: :broadway_direct},
    {code: :moulin_rouge, name: 'Moulin Rouge! The Musical', path: 'moulinrouge!themusical-newyork', provider: :lucky_seat},
    {code: :notebook, name: 'The Notebook', path: nil, provider: :telecharge},
    {code: :oh_mary, name: 'Oh, Mary!', path: nil, provider: :telecharge},
    {code: :our_town, name: 'Our Town', path: nil, provider: :telecharge},
    {code: :outsiders, name: 'The Outsiders', path: nil, provider: :telecharge},
    {code: :play_that_goes_wrong, name: 'The Play That Goes Wrong', path: nil, provider: :telecharge},
    {code: :rakugo, name: "Katsura Sunshine's Rakugo", path: nil, provider: :telecharge},
    {code: :rewatchables, name: 'The Rewatchables LIVE! Standing Room', path: nil, provider: :telecharge},
    {code: :romeo_and_juliet, name: 'Romeo + Juliet Standing Room', path: nil, provider: :telecharge},
    {code: :roommate, name: 'The Roommate', path: nil, provider: :telecharge},
    {code: :six, name: 'Six: The Musical', path: 'six-ny', provider: :broadway_direct},
    {code: :spamalot, name: "Monty Python's Spamalot", path: 'montypythonsspamalot-newyork-2023Aug', provider: :lucky_seat},
    {code: :stereophonic, name: 'Stereophonic', path: nil, provider: :telecharge},
    {code: :suffs, name: 'Suffs', path: nil, provider: :telecharge},
    {code: :sunset_blvd, name: 'Sunset Blvd.', path: 'sunsetblvd-newyork-2024Sep', provider: :lucky_seat},
    {code: :sweeney_todd, name: 'Sweeney Todd: The Demon Barber of Fleet Street', path: 'sweeney-todd-ny', provider: :broadway_direct},
    {code: :swept_away, name: 'Swept Away', path: nil, provider: :telecharge},
    {code: :tammy_faye, name: 'Tammy Faye', path: 'tammy-faye-ny', provider: :broadway_direct},
    {code: :teeth, name: 'Teeth', path: nil, provider: :telecharge},
    {code: :tommy, name: "The Who's Tommy", path: 'tommy-ny', provider: :broadway_direct},
    {code: :water_for_elephants, name: 'Water for Elephants', path: nil, provider: :telecharge},
    {code: :wicked, name: 'Wicked', path: 'wicked', provider: :broadway_direct},
    {code: :wiz, name: 'The Wiz', path: 'the-wiz-ny', provider: :broadway_direct},
  ],
)

if Rails.env.development?
  [
    {first_name: 'Mark', last_name: 'Pan', date_of_birth: 'March 31, 1993', zip_code: '10001',
     email: ENV.fetch('ADMIN_EMAIL', nil), password: ENV.fetch('ADMIN_PASSWORD', nil), confirmed_at: Time.current},
    {first_name: 'Tianyuan', last_name: 'Cui', date_of_birth: 'December 16, 1993', zip_code: '10001',
     email: 'annycuisz@gmail.com', password: 'password', confirmed_at: Time.current},
    {first_name: 'Evan', last_name: 'Copestick', date_of_birth: 'April 20, 2001', zip_code: '10022',
     email: 'evan.copestick@gmail.com', password: 'password', confirmed_at: Time.current},
    {first_name: 'Megan', last_name: 'Vogelgesang', date_of_birth: 'April 29, 2000', zip_code: '10022',
     email: 'vogelgesangmeg@gmail.com', password: 'password', confirmed_at: Time.current},
    {first_name: 'Douglas', last_name: 'Yao', date_of_birth: 'February 3, 1996', zip_code: '10001',
     email: 'dooglas.yao@gmail.com', password: 'password', confirmed_at: Time.current},
    {first_name: 'Jeremy', last_name: 'Ou', date_of_birth: 'November 28, 1996', zip_code: '10001',
     email: 'dog@berkeley.edu', password: 'password', confirmed_at: Time.current},
    {first_name: 'Andrea', last_name: 'Seet', date_of_birth: 'July 30, 1996', zip_code: '10001',
     email: 'careerbyday@gmail.com', password: 'password', confirmed_at: Time.current},
    {first_name: 'Yun Yeong', last_name: 'Jang', date_of_birth: 'April 28, 2000', zip_code: '10001',
     email: 'dianajang13@gmail.com', password: 'password', confirmed_at: Time.current},
    {first_name: 'Sarah', last_name: 'Shavin', date_of_birth: 'July 12, 1997', zip_code: '10001',
     email: 'sarahshavin@gmail.com', password: 'password', confirmed_at: Time.current},
  ].each do |attrs|
    User.create_with(attrs.except(:email)).find_or_create_by!(email: attrs[:email])
  end

  admin_user = User.find_by(email: ENV.fetch('ADMIN_EMAIL'))

  LuckySeatAccount.create_with(email: ENV.fetch('LUCKY_SEAT_EMAIL'), password: ENV.fetch('LUCKY_SEAT_PASSWORD'))
                  .find_or_create_by!(user: admin_user)
  TelechargeAccount.create_with(email: ENV.fetch('TELECHARGE_EMAIL'), password: ENV.fetch('TELECHARGE_PASSWORD'), provider: :facebook)
                   .find_or_create_by!(user: admin_user)
end
