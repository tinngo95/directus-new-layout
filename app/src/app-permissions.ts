import { Permission } from '@directus/types';

export const appRecommendedPermissions: Partial<Permission>[] = [
	{
		collection: 'axis_comments',
		action: 'read',
		permissions: {},
		fields: ['*'],
	},
	{
		collection: 'axis_files',
		action: 'create',
		permissions: {},
		fields: ['*'],
	},
	{
		collection: 'axis_files',
		action: 'read',
		permissions: {},
		fields: ['*'],
	},
	{
		collection: 'axis_files',
		action: 'update',
		permissions: { uploaded_by: { _eq: '$CURRENT_USER' } },
		fields: [
			'title',
			'description',
			'tags',
			'location',
			'folder',
			'focal_point_x',
			'focal_point_y',
			'filename_download',
		],
	},
	{
		collection: 'axis_files',
		action: 'delete',
		permissions: { uploaded_by: { _eq: '$CURRENT_USER' } },
		fields: ['*'],
	},
	{
		collection: 'axis_dashboards',
		action: 'create',
		permissions: {},
		fields: ['*'],
	},
	{
		collection: 'axis_dashboards',
		action: 'read',
		permissions: {},
		fields: ['*'],
	},
	{
		collection: 'axis_dashboards',
		action: 'update',
		permissions: {},
		fields: ['*'],
	},
	{
		collection: 'axis_dashboards',
		action: 'delete',
		permissions: {},
		fields: ['*'],
	},
	{
		collection: 'axis_panels',
		action: 'create',
		permissions: {},
		fields: ['*'],
	},
	{
		collection: 'axis_panels',
		action: 'read',
		permissions: {},
		fields: ['*'],
	},
	{
		collection: 'axis_panels',
		action: 'update',
		permissions: {},
		fields: ['*'],
	},
	{
		collection: 'axis_panels',
		action: 'delete',
		permissions: {},
		fields: ['*'],
	},
	{
		collection: 'axis_folders',
		action: 'create',
		permissions: {},
		fields: ['*'],
	},
	{
		collection: 'axis_folders',
		action: 'read',
		permissions: {},
		fields: ['*'],
	},
	{
		collection: 'axis_folders',
		action: 'update',
		permissions: {},
		fields: ['*'],
	},
	{
		collection: 'axis_folders',
		action: 'delete',
		permissions: {},
	},
	{
		collection: 'axis_users',
		action: 'read',
		permissions: {},
		fields: ['*'],
	},
	{
		collection: 'axis_users',
		action: 'update',
		permissions: {
			id: {
				_eq: '$CURRENT_USER',
			},
		},
		fields: [
			'first_name',
			'last_name',
			'email',
			'password',
			'location',
			'title',
			'description',
			'avatar',
			'language',
			'appearance',
			'theme_light',
			'theme_dark',
			'theme_light_overrides',
			'theme_dark_overrides',
			'tfa_secret',
		],
	},
	{
		collection: 'axis_roles',
		action: 'read',
		permissions: {},
		fields: ['*'],
	},
	{
		collection: 'axis_shares',
		action: 'read',
		permissions: {
			_or: [
				{
					// TODO should this be _in $CURRENT_ROLES?
					role: {
						_eq: '$CURRENT_ROLE',
					},
				},
				{
					role: {
						_null: true,
					},
				},
			],
		},
		fields: ['*'],
	},
	{
		collection: 'axis_shares',
		action: 'create',
		permissions: {},
		fields: ['*'],
	},
	{
		collection: 'axis_shares',
		action: 'update',
		permissions: {
			user_created: {
				_eq: '$CURRENT_USER',
			},
		},
		fields: ['*'],
	},
	{
		collection: 'axis_shares',
		action: 'delete',
		permissions: {
			user_created: {
				_eq: '$CURRENT_USER',
			},
		},
		fields: ['*'],
	},
	{
		collection: 'axis_flows',
		action: 'read',
		permissions: {
			trigger: {
				_eq: 'manual',
			},
		},
		fields: ['id', 'status', 'name', 'icon', 'color', 'options', 'trigger'],
	},
];

export const editablePermissionActions = ['create', 'read', 'update', 'delete', 'share'] as const;
export type EditablePermissionsAction = (typeof editablePermissionActions)[number];

export const disabledActions: Record<string, EditablePermissionsAction[]> = {
	axis_extensions: ['create', 'delete'],
};
