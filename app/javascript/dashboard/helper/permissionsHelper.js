import { CLIENT_VIEWER_PERMISSION } from 'dashboard/constants/permissions';

// CUSTOMIZAÇÃO_SYNAPSEOS: tudo o que a pessoa do cliente pode abrir: conversas,
// Dashboard executivo, Base de conhecimento, Suporte, busca e o próprio perfil.
// Rota nova fica bloqueada para ela até entrar aqui.
const CLIENT_VIEWER_ROUTES = [
  'home',
  'inbox_conversation',
  'inbox_dashboard',
  'conversation_through_inbox',
  'label_conversations',
  'conversations_through_label',
  'team_conversations',
  'conversations_through_team',
  'folder_conversations',
  'conversations_through_folders',
  'conversation_mentions',
  'conversation_through_mentions',
  'conversation_unattended',
  'conversation_through_unattended',
  'conversation_participating',
  'conversation_through_participating',
  'synapseos_dashboard',
  'synapseos_support',
  'knowledge_base_index',
  'profile_settings',
  'profile_settings_index',
  'profile_settings_mfa',
  'search',
];

export const isClientViewer = (permissions = []) =>
  permissions.includes(CLIENT_VIEWER_PERMISSION);

export const isBlockedForClientViewer = (routeName, permissions = []) =>
  isClientViewer(permissions) && !CLIENT_VIEWER_ROUTES.includes(routeName);

export const hasPermissions = (
  requiredPermissions = [],
  availablePermissions = []
) => {
  return requiredPermissions.some(permission =>
    availablePermissions.includes(permission)
  );
};

export const getCurrentAccount = ({ accounts = [] } = {}, accountId = null) => {
  return accounts.find(account => Number(account.id) === Number(accountId));
};

export const getUserPermissions = (user, accountId) => {
  const currentAccount = getCurrentAccount(user, accountId) || {};
  return currentAccount.permissions || [];
};

export const getUserRole = (user, accountId) => {
  const currentAccount = getCurrentAccount(user, accountId) || {};
  if (currentAccount.custom_role_id) {
    return 'custom_role';
  }

  return currentAccount.role || 'agent';
};

/**
 * Filters and transforms items based on user permissions.
 *
 * @param {Object} items - An object containing items to be filtered.
 * @param {Array} userPermissions - Array of permissions the user has.
 * @param {Function} getPermissions - Function to extract required permissions from an item.
 * @param {Function} [transformItem] - Optional function to transform each item after filtering.
 * @returns {Array} Filtered and transformed items.
 */
export const filterItemsByPermission = (
  items,
  userPermissions,
  getPermissions,
  transformItem = (key, item) => ({ key, ...item })
) => {
  // Helper function to check if an item has the required permissions
  const hasRequiredPermissions = item => {
    const requiredPermissions = getPermissions(item);
    return (
      requiredPermissions.length === 0 ||
      hasPermissions(requiredPermissions, userPermissions)
    );
  };

  return Object.entries(items)
    .filter(([, item]) => hasRequiredPermissions(item)) // Keep only items with required permissions
    .map(([key, item]) => transformItem(key, item)); // Transform each remaining item
};
