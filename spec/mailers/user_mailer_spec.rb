require 'rails_helper'

RSpec.describe UserMailer do
  describe 'confirmation' do
    let(:mail) { described_class.with(user:).confirmation }
    let(:user) { build(:user, :unconfirmed) }

    it 'renders subject' do
      expect(mail.subject).to eq('Welcome to BwayLotBot')
    end

    it 'renders to' do
      expect(mail.to).to eq([user.email])
    end

    it 'renders from' do
      expect(mail.from).to eq([Constants::NO_REPLY_EMAIL])
    end

    it 'renders the body' do
      expect(mail.body.encoded).to match("http://example.com/confirmations/#{user.confirm_token}")
    end
  end
end
