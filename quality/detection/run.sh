#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
build_dir="$(mktemp -d "${TMPDIR:-/tmp}/inkognito-regression.XXXXXX")"
trap 'rm -rf "$build_dir"' EXIT
export CLANG_MODULE_CACHE_PATH="$build_dir/module-cache"

swiftc -swift-version 6 -parse-as-library Inkognito/OllamaDetectionSupport.swift quality/detection/test_ollama_spans.swift -o "$build_dir/ollama"
"$build_dir/ollama"
swiftc -swift-version 6 -parse-as-library Inkognito/PIIDetectionContextPolicy.swift quality/detection/test_context_policy.swift -o "$build_dir/context"
"$build_dir/context"
swiftc -swift-version 6 -parse-as-library Inkognito/DocumentTextHeuristics.swift Inkognito/PIIDetectionContextPolicy.swift Inkognito/NativePDFContextAnalyzer.swift quality/detection/test_native_form_context.swift -o "$build_dir/native-context"
"$build_dir/native-context"
swiftc -swift-version 6 -parse-as-library Inkognito/OCRNormalizer.swift Inkognito/PIIDetectorSpanSanitizationSupport.swift quality/detection/test_name_sanitization.swift -o "$build_dir/name-sanitization"
"$build_dir/name-sanitization"
swiftc -swift-version 6 -parse-as-library Inkognito/DocumentTextHeuristics.swift Inkognito/PIIDetectionContextPolicy.swift Inkognito/PDFTextContextSupport.swift Inkognito/PDFHeaderSuppressionSupport.swift quality/detection/test_pdf_header_suppression.swift -o "$build_dir/header"
"$build_dir/header"
swiftc -swift-version 6 -parse-as-library Inkognito/PDFReviewContextSupport.swift quality/detection/test_pdf_rects.swift -o "$build_dir/pdf-rects"
"$build_dir/pdf-rects"
swiftc -swift-version 6 -parse-as-library Inkognito/DocumentTextHeuristics.swift Inkognito/PIIDetectionContextPolicy.swift Inkognito/PDFTextContextSupport.swift Inkognito/PDFHeaderSuppressionSupport.swift Inkognito/PDFReviewContextSupport.swift Inkognito/PDFDetectionReviewSupport.swift quality/detection/test_pdf_review_filter.swift -o "$build_dir/pdf-review"
"$build_dir/pdf-review"

swiftc -swift-version 6 -parse-as-library Inkognito/PIIDetectorPlaceholderSupport.swift quality/detection/test_clipboard_roundtrip.swift -o "$build_dir/clipboard"
"$build_dir/clipboard"

if [[ "${1:-}" == "--ollama" ]]; then
  swiftc -swift-version 6 -parse-as-library Inkognito/OllamaDetectionSupport.swift quality/detection/check_ollama_cases.swift -o "$build_dir/ollama-cases"
  "$build_dir/ollama-cases"
fi
