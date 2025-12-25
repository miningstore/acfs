#!/usr/bin/env bun

import { readFileSync, writeFileSync, mkdirSync } from 'fs';
import yaml from 'js-yaml';
import { resolve, dirname } from 'path';
import { ACFSManifestSchema } from './schemas.js';
import { ScriptGenerator } from './generators.js';

/**
 * ACFS Manifest Generator
 * Reads acfs.manifest.yaml and generates installer scripts with Zod validation
 */

class ManifestGenerator {
  private rootDir: string;
  private manifestPath: string;
  private outputDir: string;

  constructor() {
    // Get root directory (3 levels up from this file)
    this.rootDir = resolve(dirname(new URL(import.meta.url).pathname), '../../../');
    this.manifestPath = resolve(this.rootDir, 'acfs.manifest.yaml');
    this.outputDir = resolve(this.rootDir, 'scripts/generated');

    console.log(`📁 Root directory: ${this.rootDir}`);
    console.log(`📄 Manifest file: ${this.manifestPath}`);
    console.log(`🎯 Output directory: ${this.outputDir}`);
  }

  /**
   * Read and validate the manifest file
   */
  private loadManifest() {
    try {
      console.log('📖 Reading manifest file...');

      const manifestContent = readFileSync(this.manifestPath, 'utf8');
      const rawManifest = yaml.load(manifestContent);

      console.log('🔍 Validating manifest with Zod...');
      const manifest = ACFSManifestSchema.parse(rawManifest);

      console.log(`✅ Manifest validation passed!`);
      console.log(`   - Version: ${manifest.manifest.version}`);
      console.log(`   - Categories: ${Object.keys(manifest.categories).length}`);
      console.log(`   - Total tools: ${Object.values(manifest.categories).reduce((sum, cat) => sum + cat.tools.length, 0)}`);

      return manifest;
    } catch (error) {
      if (error instanceof Error) {
        console.error(`❌ Failed to load manifest: ${error.message}`);
      } else {
        console.error('❌ Failed to load manifest: Unknown error');
      }
      process.exit(1);
    }
  }

  /**
   * Ensure output directory exists
   */
  private ensureOutputDir() {
    try {
      mkdirSync(this.outputDir, { recursive: true });
      console.log(`📁 Output directory ready: ${this.outputDir}`);
    } catch (error) {
      console.error(`❌ Failed to create output directory: ${error}`);
      process.exit(1);
    }
  }

  /**
   * Write generated content to file
   */
  private writeScript(filename: string, content: string) {
    try {
      const filePath = resolve(this.outputDir, filename);
      writeFileSync(filePath, content, 'utf8');
      console.log(`✅ Generated: ${filename}`);

      // Make installer scripts executable
      if (filename.endsWith('.sh')) {
        const { execSync } = require('child_process');
        execSync(`chmod +x ${filePath}`);
        console.log(`🔧 Made executable: ${filename}`);
      }
    } catch (error) {
      console.error(`❌ Failed to write ${filename}: ${error}`);
      process.exit(1);
    }
  }

  /**
   * Generate all output files from manifest
   */
  async generate() {
    console.log('🚀 Starting ACFS manifest generation...');
    console.log('');

    const manifest = this.loadManifest();
    this.ensureOutputDir();

    const generator = new ScriptGenerator(manifest);

    console.log('📝 Generating scripts...');

    // Generate main installer script
    const mainInstaller = generator.generateMainInstaller();
    this.writeScript('install.sh', mainInstaller);

    // Generate individual category installers
    for (const [categoryName, category] of Object.entries(manifest.categories)) {
      const categoryScript = generator.generateCategoryInstaller(categoryName, category);
      this.writeScript(`install-${categoryName}.sh`, categoryScript);
    }

    // Generate checksums file
    const checksums = generator.generateChecksumsFile();
    this.writeScript('checksums.yaml', checksums);

    // Generate a manifest summary for the website
    const summary = {
      generated_at: new Date().toISOString(),
      version: manifest.manifest.version,
      categories: Object.keys(manifest.categories),
      total_tools: Object.values(manifest.categories).reduce((sum, cat) => sum + cat.tools.length, 0),
      install_modes: Object.keys(manifest.install_modes),
      tools_by_category: Object.entries(manifest.categories).reduce((acc, [name, category]) => {
        acc[name] = {
          description: category.description,
          tool_count: category.tools.length,
          tools: category.tools.map(tool => ({
            name: tool.name,
            description: tool.description,
            install_method: tool.install_method
          }))
        };
        return acc;
      }, {} as Record<string, any>)
    };

    this.writeScript('manifest-summary.json', JSON.stringify(summary, null, 2));

    console.log('');
    console.log('🎉 Generation completed successfully!');
    console.log('');
    console.log('📋 Generated files:');
    console.log('   - install.sh (main installer)');
    console.log('   - install-*.sh (category installers)');
    console.log('   - checksums.yaml (security verification)');
    console.log('   - manifest-summary.json (for website)');
    console.log('');
    console.log('🔍 Next steps:');
    console.log('   - Validate scripts: shellcheck scripts/generated/*.sh');
    console.log('   - Test installation: ./scripts/generated/install.sh');
    console.log('   - Update website content using manifest-summary.json');
    console.log('');
  }
}

/**
 * Run the generator
 */
if (import.meta.main) {
  const generator = new ManifestGenerator();
  await generator.generate();
}

export { ManifestGenerator };