class Api::V1::Accounts::BaseController < Api::BaseController
  include SwitchLocale
  include EnsureCurrentAccountHelper
  before_action :current_account
  before_action :deny_client_viewer_writes
  around_action :switch_locale_using_account_locale

  # CUSTOMIZAÇÃO_SYNAPSEOS: a pessoa do cliente (AccountUser#synapseos_client_viewer?)
  # só acompanha. Gravação nova fica recusada para ela até entrar aqui; os filtros
  # são POST, mas só leem.
  CLIENT_VIEWER_ALLOWED_WRITES = %w[
    api/v1/accounts/conversations#filter
    api/v1/accounts/conversations#update_last_seen
    api/v1/accounts/contacts#filter
    api/v1/accounts/notification_settings#update
    api/v1/accounts/synapseos/support_requests#create
  ].freeze

  private

  def deny_client_viewer_writes
    return if request.get? || request.head?
    return unless Current.account_user&.synapseos_client_viewer?
    return if CLIENT_VIEWER_ALLOWED_WRITES.include?("#{controller_path}##{action_name}")

    render_unauthorized('Acesso somente leitura')
  end
end
