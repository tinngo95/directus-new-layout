<script setup lang="ts">
import type { RouteLocationRaw } from 'vue-router';
import VButton from '@/components/v-button.vue';

withDefaults(
	defineProps<{
		to?: RouteLocationRaw;
		href?: string;
		target?: string;
		disabled?: boolean;
		active?: boolean;
	}>(),
	{
		/** Must be explicitly undefined so VButton can detect the active route. */
		active: undefined,
	},
);

defineEmits(['click']);
</script>

<template>
	<VButton v-bind="$props" icon small @click="$emit('click', $event)">
		<slot />
	</VButton>
</template>

<style lang="scss" scoped>
.v-button {
	--v-button-color: var(--theme--navigation--modules--button--foreground);
	--v-button-color-hover: var(--theme--navigation--modules--button--foreground-hover);
	--v-button-color-active: var(--theme--navigation--modules--button--foreground-active);
	--v-button-background-color: var(--theme--navigation--modules--button--background);
	--v-button-background-color-hover: var(--theme--navigation--modules--button--background-hover);
	--v-button-background-color-active: var(--theme--navigation--modules--button--background-active);
}

.v-button :deep(.button)::before {
	--hit-area: calc(-1 * var(--module-bar-gap) / 2);

	content: '';
	position: absolute;
	inset: var(--hit-area);
}
</style>
