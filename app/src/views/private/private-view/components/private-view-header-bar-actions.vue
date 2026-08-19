<template>
	<div class="actions">
		<slot name="prepend" />
		<slot />
		<slot name="append" />
	</div>
</template>

<style scoped>
.actions {
	position: relative;
	display: flex;
	flex-shrink: 0;
	gap: 0.25rem;
}

.actions .v-button.secondary {
	--v-icon-color: var(--theme--foreground);
}

.actions :deep(.header-button.has-label) {
	margin-inline-start: 0.25rem;
}
</style>
