import AppKit
import SwiftUI

/// Availability stays at the presentation boundary so all archive workflows run on macOS 12+.
extension View {
    @ViewBuilder
    func boltNumericTextTransition() -> some View {
        if #available(macOS 14.0, *) {
            self.contentTransition(.numericText())
        } else {
            self
        }
    }

    @ViewBuilder
    func boltButtonMenuStyle() -> some View {
        if #available(macOS 13.0, *) {
            self.menuStyle(.button)
        } else {
            self.menuStyle(.borderlessButton)
        }
    }

    @ViewBuilder
    func boltHiddenScrollContentBackground() -> some View {
        if #available(macOS 13.0, *) {
            self.scrollContentBackground(.hidden)
        } else {
            self
        }
    }

    @ViewBuilder
    func boltWindowContainerBackground(_ style: AnyShapeStyle) -> some View {
        if #available(macOS 15.0, *) {
            self.containerBackground(style, for: .window)
        } else {
            self
        }
    }

    @ViewBuilder
    func boltWindowToolbarBackgroundVisibility(_ visibility: Visibility) -> some View {
        if #available(macOS 15.0, *) {
            self.toolbarBackgroundVisibility(visibility, for: .windowToolbar)
        } else if #available(macOS 13.0, *) {
            self.toolbarBackground(visibility, for: .windowToolbar)
        } else {
            self
        }
    }

    @ViewBuilder
    func boltSafeTopBar<Bar: View>(@ViewBuilder content: () -> Bar) -> some View {
        if #available(macOS 26.0, *) {
            self.safeAreaBar(edge: .top, content: content)
        } else {
            self.safeAreaInset(edge: .top, spacing: 0, content: content)
        }
    }

    @ViewBuilder
    func boltPresentationBackground(_ style: AnyShapeStyle) -> some View {
        if #available(macOS 13.3, *) {
            self.presentationBackground(style)
        } else {
            self
        }
    }

    @ViewBuilder
    func boltPulseSymbol(isActive: Bool) -> some View {
        if #available(macOS 14.0, *) {
            self.symbolEffect(.pulse, isActive: isActive)
        } else {
            self
        }
    }

    @ViewBuilder
    func boltFocusEffectDisabled() -> some View {
        if #available(macOS 14.0, *) {
            self.focusEffectDisabled()
        } else {
            self
        }
    }

    @ViewBuilder
    func boltTrailingScrollAnchor() -> some View {
        if #available(macOS 14.0, *) {
            self.defaultScrollAnchor(.trailing)
        } else {
            self
        }
    }
}

struct BoltExplorerKeyNavigationModifier: ViewModifier {
    let onPreview: @MainActor () -> Bool
    let onMove: @MainActor (Int) -> Bool
    @State private var monitorToken: Any?

    func body(content: Content) -> some View {
        if #available(macOS 14.0, *) {
            content
                .onKeyPress(.space) { onPreview() ? .handled : .ignored }
                .onKeyPress(.return) { onPreview() ? .handled : .ignored }
                .onKeyPress(.upArrow) { onMove(-1) ? .handled : .ignored }
                .onKeyPress(.downArrow) { onMove(1) ? .handled : .ignored }
        } else {
            content
                .onAppear {
                    guard monitorToken == nil else { return }
                    monitorToken = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
                        guard event.modifierFlags.intersection([.command, .control, .option]).isEmpty,
                              let window = (NSApp as NSApplication?)?.keyWindow,
                              window.identifier?.rawValue == "boltzip.main",
                              window.attachedSheet == nil,
                              !(window.firstResponder is NSTextView) else { return event }
                        let handled = MainActor.assumeIsolated {
                            switch event.keyCode {
                            case 49, 36: return onPreview()
                            case 126: return onMove(-1)
                            case 125: return onMove(1)
                            default: return false
                            }
                        }
                        return handled ? nil : event
                    }
                }
                .onDisappear {
                    if let token = monitorToken { NSEvent.removeMonitor(token) }
                    monitorToken = nil
                }
        }
    }
}
