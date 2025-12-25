/** @type {import('next').NextConfig} */
const nextConfig = {
  output: 'export',
  trailingSlash: true,
  skipTrailingSlashRedirect: true,
  images: {
    unoptimized: true
  },
  experimental: {
    turbo: {
      rules: {
        '*.css': ['css-loader']
      }
    }
  }
}

module.exports = nextConfig