import { z } from 'zod';

/**
 * Zod schemas for ACFS manifest validation
 */

export const InstallMethodSchema = z.enum([
  'apt',
  'npm',
  'cargo',
  'pip',
  'script',
  'git',
  'github_release',
  'official'
]);

export const ToolSchema = z.object({
  name: z.string(),
  description: z.string(),
  install_method: InstallMethodSchema,
  package: z.string().optional(),
  url: z.string().url().optional(),
  repo: z.string().optional(),
  target: z.string().optional(),
  post_install: z.string().optional(),
  verify_command: z.string(),
  alias: z.string().optional(),
  version: z.string().optional()
});

export const CategorySchema = z.object({
  description: z.string(),
  tools: z.array(ToolSchema)
});

export const InstallModeSchema = z.object({
  description: z.string(),
  sudo_mode: z.enum(['passwordless', 'standard']),
  confirmation_dialogs: z.boolean(),
  safety_checks: z.enum(['minimal', 'full'])
});

export const ConfigItemSchema = z.object({
  template: z.string().optional(),
  target: z.string().optional()
});

export const StateTrackingSchema = z.object({
  file: z.string(),
  checkpoints: z.array(z.string())
});

export const ConfigSchema = z.union([
  ConfigItemSchema,
  StateTrackingSchema,
  z.record(z.string(), ConfigItemSchema)
]);

export const SecuritySchema = z.object({
  checksum_verification: z.boolean(),
  https_only: z.boolean(),
  checksum_file: z.string()
});

export const ManifestContentSchema = z.object({
  version: z.string(),
  description: z.string(),
  target_os: z.string(),
  min_version: z.string(),
  target_version: z.string()
});

export const ACFSManifestSchema = z.object({
  manifest: ManifestContentSchema,
  install_modes: z.record(z.string(), InstallModeSchema),
  categories: z.record(z.string(), CategorySchema),
  configs: z.record(z.string(), z.union([
    z.record(z.string(), ConfigItemSchema),
    StateTrackingSchema
  ])),
  security: SecuritySchema
});

export type Tool = z.infer<typeof ToolSchema>;
export type Category = z.infer<typeof CategorySchema>;
export type InstallMode = z.infer<typeof InstallModeSchema>;
export type ACFSManifest = z.infer<typeof ACFSManifestSchema>;
export type InstallMethod = z.infer<typeof InstallMethodSchema>;
export type SecurityConfig = z.infer<typeof SecuritySchema>;