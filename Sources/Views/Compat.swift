// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 huamidev
//
//  Compat.swift
//  iOS 15（iPhone 7 / iOS 15.8.8）与 iOS 16/17 API 的回退实现。
//

import SwiftUI

/// iOS 16 没有 ContentUnavailableView，这里补一个观感接近的占位视图；17 及以上直接用系统的。
struct EmptyStatePlaceholder: View {
    private let title: LocalizedStringKey
    private let systemImage: String
    private let description: Text?

    init(_ title: LocalizedStringKey, systemImage: String, description: Text? = nil) {
        self.title = title
        self.systemImage = systemImage
        self.description = description
    }

    var body: some View {
        if #available(iOS 17.0, *) {
            if let description {
                ContentUnavailableView(title, systemImage: systemImage, description: description)
            } else {
                ContentUnavailableView(title, systemImage: systemImage)
            }
        } else {
            VStack(spacing: 10) {
                Image(systemName: systemImage)
                    .font(.system(size: 44))
                    .foregroundStyle(.secondary)
                Text(title)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.primary)
                description?
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 44)
            .padding(.horizontal, 24)
            .listRowBackground(Color.clear)
        }
    }
}

/// 搜索无结果占位，对应 ContentUnavailableView.search(text:)。
struct SearchEmptyPlaceholder: View {
    let text: String

    var body: some View {
        if #available(iOS 17.0, *) {
            ContentUnavailableView.search(text: text)
        } else {
            EmptyStatePlaceholder("No Results", systemImage: "magnifyingglass",
                                  description: Text("No keys match “\(text)”."))
        }
    }
}

extension View {
    /// iOS 17 才有 listSectionSpacing，16 上原样返回。
    @ViewBuilder func compatListSectionSpacing(_ value: CGFloat) -> some View {
        if #available(iOS 17.0, *) {
            self.listSectionSpacing(value)
        } else {
            self
        }
    }

    /// autocorrectionDisabled 是 iOS 16 才有的；iOS 15 用旧接口。
    @ViewBuilder func compatAutocorrectionDisabled() -> some View {
        if #available(iOS 16.0, *) {
            self.autocorrectionDisabled()
        } else {
            self.disableAutocorrection(true)
        }
    }

    /// iOS 15 的 fullScreenCover 不能下拉关闭，无需额外处理。
    @ViewBuilder func compatInteractiveDismissDisabled() -> some View {
        if #available(iOS 16.0, *) {
            self.interactiveDismissDisabled()
        } else {
            self
        }
    }

    /// iOS 15 的 sheet 固定整页，16 起才支持自定义 detents。
    @ViewBuilder func compatMediumLargeDetents() -> some View {
        if #available(iOS 16.0, *) {
            self.presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        } else {
            self
        }
    }

    @ViewBuilder func compatMediumDetent() -> some View {
        if #available(iOS 16.0, *) {
            self.presentationDetents([.medium])
        } else {
            self
        }
    }

    @ViewBuilder func compatHeightDetent(_ height: CGFloat) -> some View {
        if #available(iOS 16.0, *) {
            self.presentationDetents([.height(height)])
                .presentationDragIndicator(.visible)
        } else {
            self
        }
    }
}

/// SwiftUI 原生 LabeledContent 的 iOS 15 等价实现，参数签名保持一致。
struct CompatLabeledContent<Label: View, Content: View>: View {
    private let label: Label
    private let content: Content

    init(@ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        self.content = content()
        self.label = label()
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            label
                .layoutPriority(1)
            Spacer(minLength: 8)
            content
        }
    }
}

extension CompatLabeledContent where Label == Text {
    init(_ titleKey: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.label = Text(titleKey)
        self.content = content()
    }
}

extension CompatLabeledContent where Label == Text, Content == Text {
    init(_ titleKey: LocalizedStringKey, value: String) {
        self.label = Text(titleKey)
        self.content = Text(value)
    }
}

/// TextField(axis: .vertical) 是 iOS 16 的 API；iOS 15 退回单行输入。
struct CompatMultilineTextField: View {
    let title: LocalizedStringKey
    @Binding var text: String

    init(_ title: LocalizedStringKey, text: Binding<String>) {
        self.title = title
        self._text = text
    }

    var body: some View {
        if #available(iOS 16.0, *) {
            TextField(title, text: $text, axis: .vertical)
        } else {
            TextField(title, text: $text)
        }
    }
}
