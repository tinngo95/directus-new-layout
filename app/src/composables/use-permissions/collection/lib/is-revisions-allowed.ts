import { usePermissionsStore } from '@/stores/permissions';
import { computed } from 'vue';

export const isRevisionsAllowed = () => {
	const { hasPermission } = usePermissionsStore();

	return computed(() => hasPermission('axis_revisions', 'read'));
};
