<script lang="ts" setup>
import type { RouteLocationRaw } from 'vue-router';
import VButton from '@/components/v-button.vue';
import VIcon from '@/components/v-icon/v-icon.vue';

defineProps<{
	icon: string;
	label?: string;
	variant?: 'solid' | 'ghost';
	disabled?: boolean;
	loading?: boolean;
	secondary?: boolean;
	outlined?: boolean;
	to?: RouteLocationRaw;
	href?: string;
	download?: string;
	active?: boolean;
}>();

defineEmits<{
	click: [];
}>();
</script>

<template>
	<VButton
		class="header-button"
		:class="[variant === 'ghost' ? 'ghost' : undefined, { 'has-label': !!label }]"
		:disabled
		:active
		:loading
		:secondary
		:outlined
		:to
		:href
		:download
		:icon="!label"
		small
		exact
		@click="$emit('click')"
	>
		<VIcon v-if="!label" :name="icon" />
		<span v-else>{{ label }}</span>
		<template #append-outer><slot name="append-outer" /></template>
	</VButton>
</template>

<style scoped lang="scss">
.header-button.ghost {
	--v-button-color: var(--theme--foreground);
	--v-button-color-hover: var(--theme--foreground-accent);
	--v-button-color-active: var(--theme--foreground-accent);
	--v-button-background-color: transparent;
	--v-button-background-color-hover: var(--theme--background-accent);
	--v-button-background-color-active: var(--theme--background-accent);
	--v-button-background-color-disabled: transparent;
	--v-button-color-disabled: var(--theme--foreground-subdued);
}

.header-button.has-label :deep(.button.small) {
	--v-button-min-width: 5.5rem;

	padding-inline: 0.875rem;
}
</style>
