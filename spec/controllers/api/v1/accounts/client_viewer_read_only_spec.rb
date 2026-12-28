require 'rails_helper'

# CUSTOMIZAÇÃO_SYNAPSEOS: a pessoa do cliente (SYNAPSEOS_CLIENT_VIEWERS) só lê.
RSpec.describe 'Pessoa do cliente somente leitura', type: :request do
  let(:account) { create(:account) }
  let(:viewer) { create(:user, account: account, role: :agent) }
  let(:agent) { create(:user, account: account, role: :agent) }
  let(:conversation) { create(:conversation, account: account) }
  let(:base) { "/api/v1/accounts/#{account.id}" }
  let(:conversation_url) { "#{base}/conversations/#{conversation.display_id}" }

  before { [viewer, agent].each { |user| create(:inbox_member, inbox: conversation.inbox, user: user) } }

  around { |example| with_modified_env(SYNAPSEOS_CLIENT_VIEWERS: 'cliente@teste.local') { example.run } }

  def as(user, verb, url, params = {})
    public_send(verb, url, params: params, headers: user.create_new_auth_token, as: :json)
    response
  end

  context 'with the client viewer' do
    before { viewer.update_columns(email: 'cliente@teste.local', uid: 'cliente@teste.local') } # rubocop:disable Rails/SkipsModelValidations

    it 'lê a conversa e as mensagens' do
      expect(as(viewer, :get, conversation_url)).to have_http_status(:success)
      expect(as(viewer, :get, "#{conversation_url}/messages")).to have_http_status(:success)
      expect(as(viewer, :post, "#{conversation_url}/update_last_seen")).to have_http_status(:success)
    end

    it 'não responde ao cliente nem escreve nota' do
      expect do
        expect(as(viewer, :post, "#{conversation_url}/messages", content: 'oi')).to have_http_status(:unauthorized)
        expect(as(viewer, :post, "#{conversation_url}/messages", content: 'oi', private: true)).to have_http_status(:unauthorized)
      end.not_to(change { conversation.messages.count })
    end

    it 'não resolve a conversa nem edita o contato' do
      expect(as(viewer, :post, "#{conversation_url}/toggle_status", status: 'resolved')).to have_http_status(:unauthorized)
      expect(as(viewer, :patch, "#{base}/contacts/#{conversation.contact_id}", name: 'Outro')).to have_http_status(:unauthorized)
      expect(conversation.reload.status).to eq('open')
      expect(conversation.contact.reload.name).not_to eq('Outro')
    end
  end

  it 'não muda nada para o agente comum' do
    expect(as(agent, :post, "#{conversation_url}/messages", content: 'oi')).to have_http_status(:success)
  end
end
