require 'rails_helper'

# CUSTOMIZAÇÃO_SYNAPSEOS: a pessoa do cliente está na caixa, mas nunca recebe conversa.
RSpec.describe Inbox do
  let(:account) { create(:account) }
  let(:inbox) { create(:inbox, account: account, enable_auto_assignment: true) }
  let(:viewer) { create(:user, account: account, role: :agent, email: 'cliente@teste.local') }
  let(:agent) { create(:user, account: account, role: :agent) }

  before do
    create(:inbox_member, inbox: inbox, user: viewer)
    allow(OnlineStatusTracker).to receive(:get_available_users).and_return({ viewer.id.to_s => 'online', agent.id.to_s => 'online' })
  end

  around { |example| with_modified_env(SYNAPSEOS_CLIENT_VIEWERS: 'Cliente@teste.local') { example.run } }

  it 'deixa a conversa nova sem responsável quando só a pessoa do cliente está online' do
    expect(create(:conversation, account: account, inbox: inbox).reload.assignee).to be_nil
  end

  it 'entrega a conversa nova ao agente comum' do
    create(:inbox_member, inbox: inbox, user: agent)
    3.times { expect(create(:conversation, account: account, inbox: inbox).reload.assignee).to eq(agent) }
  end

  it 'não aparece na lista de responsáveis nem na distribuição nova' do
    create(:inbox_member, inbox: inbox, user: agent)
    expect(inbox.assignable_agents).to eq([agent])
    expect(inbox.available_agents.map(&:user)).to eq([agent])
  end

  it 'volta a receber quando sai da lista' do
    with_modified_env SYNAPSEOS_CLIENT_VIEWERS: '' do
      expect(create(:conversation, account: account, inbox: inbox).reload.assignee).to eq(viewer)
    end
  end
end
