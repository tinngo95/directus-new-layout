<script setup lang="ts">
import VIcon from '@/components/v-icon/v-icon.vue';
</script>

<template>
	<footer class="nav-footer">
		<hr class="divider" />
		<a href="https://directus.io" target="_blank" rel="noopener noreferrer">
			<VIcon name="directus" class="directus-logo" />
			<span>Powered by Directus</span>
		</a>
	</footer>
</template>

<style lang="scss" scoped>
.nav-footer {
	flex-shrink: 0;
	padding: 0 0.6875rem 0.6565rem;
}

.divider {
	inline-size: calc(100% - 0.875rem);
	margin: 0 auto 0.6565rem;
	border: solid;
	border-color: var(--theme--navigation--list--divider--border-color);
	border-width: var(--theme--border-width) 0 0;
}

a {
	display: flex;
	align-items: center;
	justify-content: center;
	gap: 0.5rem;
	inline-size: 100%;
	min-block-size: 2.625rem;
	padding-inline: 0.75rem;
	color: var(--theme--navigation--list--foreground);
	font-size: 0.6875rem;
	font-weight: 600;
	text-decoration: none;
	white-space: nowrap;
	background-color: var(--theme--background-normal);
	border-radius: var(--theme--border-radius);

	&:hover {
		background-color: var(--theme--background-accent);
	}
}

.directus-logo {
	--v-icon-color: var(--theme--navigation--list--foreground);
	flex-shrink: 0;
}
</style>
