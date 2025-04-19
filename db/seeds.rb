# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
broadway_direct_shows = [
  {code: :aladdin, name: 'Aladdin', path: 'aladdin'},
  {code: :death_becomes_her, name: 'Death Becomes Her', path: 'dbh-nyc'},
  {code: :elf, name: 'Elf', path: 'elf-ny'},
  {code: :lion_king, name: 'The Lion King', path: 'the-lion-king'},
  {code: :mj, name: 'MJ: The Musical', path: 'mj-ny'},
  {code: :redwood, name: 'Redwood', path: 'redwood-ny'},
  {code: :six, name: 'Six: The Musical', path: 'six-ny'},
  {code: :stranger_things, name: 'Stranger Things: The First Shadow', path: 'st-nyc'},
  {code: :sweeney_todd, name: 'Sweeney Todd: The Demon Barber of Fleet Street', path: 'sweeney-todd-ny'},
  {code: :tammy_faye, name: 'Tammy Faye', path: 'tammy-faye-ny'},
  {code: :tommy, name: "The Who's Tommy", path: 'tommy-ny'},
  {code: :wicked, name: 'Wicked', path: 'wicked'},
  {code: :wiz, name: 'The Wiz', path: 'the-wiz-ny'},
]
lucky_seat_shows = [
  {code: :book_of_mormon, name: 'The Book of Mormon', path: 'thebookofmormon-newyork'},
  {code: :cabaret, name: 'Cabaret at the Kit Kat Club', path: 'cabaretatthekitkatclub-newyork-2023Oct'},
  {code: :hadestown, name: 'Hadestown', path: 'hadestown-newyork'},
  {code: :illinoise, name: 'Illinoise', path: 'illinoise-newyork-2024Apr'},
  {code: :last_five_years, name: 'The Last Five Years', path: 'thelastfiveyears-newyork-2025Apr'},
  {code: :moulin_rouge, name: 'Moulin Rouge! The Musical', path: 'moulinrouge!themusical-newyork'},
  {code: :spamalot, name: "Monty Python's Spamalot", path: 'montypythonsspamalot-newyork-2023Aug'},
  {code: :sunset_blvd, name: 'Sunset Blvd.', path: 'sunsetblvd-newyork-2024Sep'},
]
telecharge_shows = [
  {code: :back_to_the_future, name: 'Back to the Future: The Musical'},
  {code: :blood_quilt, name: 'The Blood Quilt'},
  {code: :boop, name: 'Boop! The Musical'},
  {code: :dead_outlaw, name: 'Dead Outlaw'},
  {code: :dnd, name: 'Dungeons & Dragons: The Twenty-Sided Tavern'},
  {code: :dorian_gray, name: 'The Picture of Dorian Gray'},
  {code: :drag, name: 'Drag: The Musical'},
  {code: :empire, name: 'Empire: The Musical'},
  {code: :floyd_collins, name: 'Floyd Collins'},
  {code: :gatsby, name: 'The Great Gatsby'},
  {code: :ghosts, name: 'Ghosts'},
  {code: :good_night_good_luck, name: 'Good Night, and Good Luck'},
  {code: :gypsy, name: 'Gypsy'},
  {code: :hells_kitchen, name: "Hell's Kitchen"},
  {code: :hills_of_california, name: 'The Hills of California'},
  {code: :job, name: 'Job'},
  {code: :john_proctor, name: 'John Proctor is the Villain'},
  {code: :left_on_tenth, name: 'Left on Tenth'},
  {code: :little_shop_of_horrors, name: 'Little Shop of Horrors'},
  {code: :mama_im_a_big_girl_now, name: "Mama I'm a Big Girl Now"},
  {code: :maybe_happy_ending, name: 'Maybe Happy Ending'},
  {code: :mcneal, name: 'McNEAL'},
  {code: :notebook, name: 'The Notebook'},
  {code: :oh_mary, name: 'Oh, Mary!'},
  {code: :operation_mincemeat, name: 'Operation Mincemeat: A New Musical'},
  {code: :othello, name: 'Othello'},
  {code: :our_town, name: 'Our Town'},
  {code: :outsiders, name: 'The Outsiders'},
  {code: :play_that_goes_wrong, name: 'The Play That Goes Wrong'},
  {code: :rakugo, name: "Katsura Sunshine's Rakugo"},
  {code: :real_women_have_curves, name: 'Real Women Have Curves'},
  {code: :rewatchables, name: 'The Rewatchables LIVE! Standing Room'},
  {code: :romeo_and_juliet, name: 'Romeo + Juliet Standing Room'},
  {code: :roommate, name: 'The Roommate'},
  {code: :smash, name: 'SMASH'},
  {code: :stereophonic, name: 'Stereophonic'},
  {code: :suffs, name: 'Suffs'},
  {code: :swept_away, name: 'Swept Away'},
  {code: :teeth, name: 'Teeth'},
  {code: :water_for_elephants, name: 'Water for Elephants'},
]

Show.insert_all( # rubocop:disable Rails/SkipsModelValidations # Okay to do this in seeds.rb.
  [
    *broadway_direct_shows.map { |hsh| hsh.merge(provider: :broadway_direct) },
    *lucky_seat_shows.map { |hsh| hsh.merge(provider: :lucky_seat) },
    *telecharge_shows.map { |hsh| hsh.merge(path: nil, provider: :telecharge) },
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
    {first_name: 'Aynaz', last_name: 'Khodayari', date_of_birth: 'June 16, 1996', zip_code: '10001',
     email: 'aynazkhodayari@yahoo.ca', password: 'password', confirmed_at: Time.current},
  ].each do |attrs|
    User.create_with(attrs.except(:email)).find_or_create_by!(email: attrs[:email])
  end

  admin_user = User.find_by(email: ENV.fetch('ADMIN_EMAIL'))

  LuckySeatAccount.create_with(email: ENV.fetch('LUCKY_SEAT_EMAIL'), password: ENV.fetch('LUCKY_SEAT_PASSWORD'))
                  .find_or_create_by!(user: admin_user)

  %w[facebook linkedin twitter].each do |provider|
    TelechargeAccount.create_with(email: ENV.fetch("TELECHARGE_#{provider.upcase}_EMAIL"),
                                  username: provider == 'twitter' ? ENV.fetch('TELECHARGE_TWITTER_USERNAME') : nil,
                                  password: ENV.fetch("TELECHARGE_#{provider.upcase}_PASSWORD"),
                                  provider:)
                     .find_or_create_by!(user: admin_user)
  end
end
