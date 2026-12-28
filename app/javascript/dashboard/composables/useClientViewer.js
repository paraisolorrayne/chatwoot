import { computed } from 'vue';
import { useMapGetter } from 'dashboard/composables/store';
import {
  getUserPermissions,
  isClientViewer,
} from 'dashboard/helper/permissionsHelper';

// CUSTOMIZAÇÃO_SYNAPSEOS: a pessoa do cliente só acompanha. As telas escondem o
// que grava; quem recusa de fato é Api::V1::Accounts::BaseController.
export function useClientViewer() {
  const currentUser = useMapGetter('getCurrentUser');
  const accountId = useMapGetter('getCurrentAccountId');
  const clientViewer = computed(() =>
    isClientViewer(getUserPermissions(currentUser.value, accountId.value))
  );
  return { clientViewer };
}
