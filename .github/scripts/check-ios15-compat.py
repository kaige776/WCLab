#!/usr/bin/env python3
"""Verify that the app sources stay compatible with iOS 15.0.

All iOS 16+ SwiftUI APIs must live behind #available checks in
Sources/Views/Compat.swift; everything else uses iOS 15 equivalents.
"""
import glob
import re
import sys

ROOT = __import__("os").path.dirname(__import__("os").path.dirname(
    __import__("os").path.dirname(__import__("os").path.abspath(__file__))))

BANNED = [
    r"\bNavigationStack\b",
    r"\bnavigationDestination\(",
    r"\bLabeledContent\b",
    r"\bShareLink\b",
    r"\.topBarTrailing\b",
    r"\.topBarLeading\b",
    r"\.presentationDetents\(",
    r"\.presentationDragIndicator\(",
    r"\.autocorrectionDisabled\(\)",
    r"\.interactiveDismissDisabled\(\)",
    r"axis:\s*\.vertical",
    r"Task\.sleep\(for:\s*\.",
    r"\bContentUnavailableView\b",
    r"\.listSectionSpacing\(",
]

errors = []
for path in sorted(glob.glob(f"{ROOT}/Sources/**/*.swift", recursive=True)):
    if path.endswith("/Compat.swift"):
        continue
    for lineno, line in enumerate(open(path), 1):
        for pattern in BANNED:
            if re.search(pattern, line):
                errors.append(f"{path}:{lineno}: iOS 16+ API: {line.strip()}")

project = open(f"{ROOT}/project.yml").read()
if 'iOS: "15.0"' not in project:
    errors.append("project.yml: deployment target is not iOS 15.0")
pbx = open(f"{ROOT}/WCLab.xcodeproj/project.pbxproj").read()
if pbx.count("IPHONEOS_DEPLOYMENT_TARGET = 15.0;") < 2:
    errors.append("project.pbxproj: deployment target is not iOS 15.0")

if errors:
    print("iOS 15 compatibility check FAILED:", file=sys.stderr)
    for e in errors:
        print("  " + e, file=sys.stderr)
    sys.exit(1)
print("iOS 15 compatibility check OK")
