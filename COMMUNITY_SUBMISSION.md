# ArtCraft Community Catalog Submission Metadata

## Catalog Entry (`launcher-catalog.toml`)

```toml
[[apps]]
id = "memocraft"
name = "MemoCraft"
kind = "community"
publisher = "mofinnear"
tagline = "Lightweight native macOS Markdown memo & #tag note app"
repo = "mofinnear/memocraft"
mac_bundle_id = "io.github.mofinnear.memocraft"
mac_bundle_name = "MemoCraft"
```

## Compliance Checklist

- [x] Open-source under MIT License (`LICENSE`)
- [x] Own reverse-DNS Bundle ID (`io.github.mofinnear.memocraft`)
- [x] Universal macOS binary (`arm64` + `x86_64`), `LSMinimumSystemVersion = 13.0`
- [x] Automated GitHub Actions release producing `memocraft-<version>-macos-universal.dmg` + `SHA256SUMS.txt`
- [x] 512×512 PNG catalog icon (`assets/memocraft-512.png`, 29.7 KiB < 256 KiB)
- [x] Community ad-hoc signed (`mac_team` omitted; open-only mode)
