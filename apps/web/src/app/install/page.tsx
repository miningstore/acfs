'use client'

import { useState, useEffect } from 'react'
import { useSearchParams } from 'next/navigation'
import Link from 'next/link'

export default function InstallPage() {
  const searchParams = useSearchParams()
  const mode = searchParams.get('mode') || 'safe'
  const [copied, setCopied] = useState(false)

  const installCommand = `curl -fsSL https://raw.githubusercontent.com/your-repo/acfs/main/install.sh | bash -s -- --mode=${mode}`

  const copyToClipboard = async () => {
    try {
      await navigator.clipboard.writeText(installCommand)
      setCopied(true)
      setTimeout(() => setCopied(false), 2000)
    } catch (err) {
      console.error('Failed to copy:', err)
    }
  }

  useEffect(() => {
    // Store the selected mode in localStorage for future reference
    localStorage.setItem('acfs-install-mode', mode)
  }, [mode])

  return (
    <main className="container mx-auto px-4 py-8">
      <div className="max-w-4xl mx-auto">
        <div className="mb-8">
          <Link
            href="/"
            className="text-primary hover:underline"
          >
            ← Back to Setup Wizard
          </Link>
        </div>

        <div className="space-y-8">
          <div className="text-center">
            <h1 className="text-3xl font-bold mb-4">
              ACFS Installation - {mode === 'vibe' ? 'Vibe Mode 🎯' : 'Safe Mode 🛡️'}
            </h1>
            <p className="text-muted-foreground max-w-2xl mx-auto">
              {mode === 'vibe'
                ? 'Passwordless sudo installation optimized for experimentation and throwaway VPS environments.'
                : 'Standard security installation with confirmation dialogs, recommended for production servers.'
              }
            </p>
          </div>

          <div className="bg-card border border-border rounded-lg p-6">
            <h2 className="text-xl font-semibold mb-4">Installation Command</h2>
            <p className="text-muted-foreground mb-4">
              Run this command on your Ubuntu 22.04+ server to begin the ACFS installation:
            </p>

            <div className="bg-muted/50 border rounded-lg p-4">
              <div className="flex items-center justify-between">
                <code className="flex-1 text-sm font-mono break-all pr-4">
                  {installCommand}
                </code>
                <button
                  onClick={copyToClipboard}
                  className="px-3 py-1 bg-primary text-primary-foreground rounded text-sm hover:bg-primary/90 transition-colors flex-shrink-0"
                >
                  {copied ? '✓ Copied!' : 'Copy'}
                </button>
              </div>
            </div>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            <div className="bg-card border border-border rounded-lg p-6">
              <h3 className="text-lg font-semibold mb-3">🚀 What Happens Next</h3>
              <ul className="space-y-2 text-sm text-muted-foreground">
                <li>• Ubuntu version check and upgrade (if needed)</li>
                <li>• Installation of 35+ development tools</li>
                <li>• Shell environment configuration</li>
                <li>• AI coding agents setup</li>
                <li>• Multi-agent coordination system</li>
                <li>• Project structure initialization</li>
              </ul>
            </div>

            <div className="bg-card border border-border rounded-lg p-6">
              <h3 className="text-lg font-semibold mb-3">⏱️ Timeline</h3>
              <div className="space-y-2 text-sm">
                <div className="flex justify-between">
                  <span className="text-muted-foreground">System Check:</span>
                  <span>~2 mins</span>
                </div>
                <div className="flex justify-between">
                  <span className="text-muted-foreground">Tool Installation:</span>
                  <span>~20 mins</span>
                </div>
                <div className="flex justify-between">
                  <span className="text-muted-foreground">Configuration:</span>
                  <span>~5 mins</span>
                </div>
                <div className="flex justify-between">
                  <span className="text-muted-foreground">Verification:</span>
                  <span>~3 mins</span>
                </div>
                <div className="border-t pt-2 mt-2">
                  <div className="flex justify-between font-semibold">
                    <span>Total Time:</span>
                    <span>~30 mins</span>
                  </div>
                </div>
              </div>
            </div>
          </div>

          <div className="bg-card border border-border rounded-lg p-6">
            <h3 className="text-lg font-semibold mb-3">📋 Installation Categories</h3>
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4 text-sm">
              <div>
                <h4 className="font-medium text-blue-600 mb-2">Shell Environment</h4>
                <ul className="text-muted-foreground space-y-1">
                  <li>• zsh + oh-my-zsh</li>
                  <li>• powerlevel10k theme</li>
                  <li>• lsd, eza, atuin</li>
                  <li>• fzf, zoxide, direnv</li>
                </ul>
              </div>
              <div>
                <h4 className="font-medium text-green-600 mb-2">Languages</h4>
                <ul className="text-muted-foreground space-y-1">
                  <li>• Bun (JavaScript)</li>
                  <li>• uv (Python)</li>
                  <li>• Rust/Cargo</li>
                  <li>• Go</li>
                </ul>
              </div>
              <div>
                <h4 className="font-medium text-purple-600 mb-2">Dev Tools</h4>
                <ul className="text-muted-foreground space-y-1">
                  <li>• tmux, ripgrep</li>
                  <li>• ast-grep, lazygit</li>
                  <li>• bat, neovim</li>
                </ul>
              </div>
              <div>
                <h4 className="font-medium text-orange-600 mb-2">AI Agents</h4>
                <ul className="text-muted-foreground space-y-1">
                  <li>• Claude Code</li>
                  <li>• Codex CLI</li>
                  <li>• Gemini CLI</li>
                </ul>
              </div>
              <div>
                <h4 className="font-medium text-red-600 mb-2">Cloud Tools</h4>
                <ul className="text-muted-foreground space-y-1">
                  <li>• PostgreSQL 18</li>
                  <li>• Vault, Wrangler</li>
                  <li>• Supabase, Vercel</li>
                </ul>
              </div>
              <div>
                <h4 className="font-medium text-indigo-600 mb-2">Coordination</h4>
                <ul className="text-muted-foreground space-y-1">
                  <li>• MCP Agent Mail</li>
                  <li>• Beads Viewer</li>
                  <li>• Memory System</li>
                </ul>
              </div>
            </div>
          </div>

          <div className="bg-yellow-50 border border-yellow-200 rounded-lg p-6">
            <h3 className="text-lg font-semibold mb-3 text-yellow-800">⚠️ Important Notes</h3>
            <ul className="space-y-2 text-sm text-yellow-700">
              <li>• Ensure you have sudo access on your Ubuntu server</li>
              <li>• The installation is idempotent - it can safely resume after interruption</li>
              <li>• Installation progress is saved to ~/.acfs/state.json</li>
              <li>• All upstream scripts are verified with checksums</li>
              {mode === 'vibe' && (
                <li>• <strong>Vibe Mode:</strong> Configures passwordless sudo for convenience</li>
              )}
              {mode === 'safe' && (
                <li>• <strong>Safe Mode:</strong> Maintains standard security restrictions</li>
              )}
            </ul>
          </div>

          <div className="text-center">
            <Link
              href="/"
              className="inline-flex items-center px-6 py-3 border border-border rounded-lg hover:bg-muted transition-colors"
            >
              ← Back to Setup Wizard
            </Link>
          </div>
        </div>
      </div>
    </main>
  )
}