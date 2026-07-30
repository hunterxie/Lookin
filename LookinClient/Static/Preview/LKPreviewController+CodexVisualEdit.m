//
//  LKPreviewController+CodexVisualEdit.m
//  Lookin
//

#import "LKPreviewController+CodexVisualEdit.h"
#import "LKStaticHierarchyDataSource.h"
#import "LKPreviewView.h"
#import "LKDisplayItemNode.h"
#import "LKWindowToolbarHelper.h"
#import "LookinAppInfo.h"
#import "LookinHierarchyInfo.h"
#import "LookinAttribute.h"
#import "LookinAttributesGroup.h"
#import "LookinAttributesSection.h"
#import "LookinAutoLayoutConstraint.h"
#import "LookinAutoLayoutConstraint+LookinClient.h"
#import "LookinIvarTrace.h"
#import <objc/runtime.h>
#import <signal.h>

static NSString * const LKCodexProjectPathDefaultsPrefix = @"LKCodexProjectPath_";

@interface LKPreviewController ()

@property(nonatomic, strong) LKHierarchyDataSource *dataSource;
@property(nonatomic, strong) LKPreviewView *previewView;
@property(nonatomic, strong) LookinDisplayItem *rightClickingDisplayItem;
@property(nonatomic, assign) NSPoint rightClickingPointInPreview;

@end

@interface LKPreviewController (CodexVisualEditPrivate) <NSTextViewDelegate>

@property(nonatomic, strong) NSMutableArray<LookinDisplayItem *> *codexSelectedItems;
@property(nonatomic, strong) NSMutableArray<NSDictionary *> *pendingCodexEdits;
@property(nonatomic, strong) NSMutableArray<NSView *> *codexBadgeViews;
@property(nonatomic, strong) NSMutableArray<NSView *> *codexMentionBadgeViews;
@property(nonatomic, strong) NSWindow *codexProgressWindow;
@property(nonatomic, strong) NSPanel *codexEditorPanel;
@property(nonatomic, strong) NSTextView *codexEditorTextView;
@property(nonatomic, strong) NSTextView *codexEditorInputTextView;
@property(nonatomic, strong) NSTextField *codexEditorTargetLabel;
@property(nonatomic, strong) NSButton *codexEditorExecuteButton;
@property(nonatomic, strong) NSButton *codexEditorStopButton;
@property(nonatomic, strong) NSTextField *codexEditorStatusLabel;
@property(nonatomic, strong) NSProgressIndicator *codexEditorProgressIndicator;
@property(nonatomic, strong) NSTask *codexRunningTask;
@property(nonatomic, copy) NSArray<LookinDisplayItem *> *codexEditorCurrentItems;
@property(nonatomic, strong) NSMutableArray<LookinDisplayItem *> *codexEditorMentionedItems;
@property(nonatomic, strong) id codexEditorKeyDownMonitor;
@property(nonatomic, assign) BOOL codexEditorIsRunning;
@property(nonatomic, assign) BOOL codexEditorDidRequestStop;

@end

@implementation LKPreviewController (CodexVisualEdit)


#pragma mark - Associated State

- (NSMutableArray<LookinDisplayItem *> *)codexSelectedItems {
    NSMutableArray *items = objc_getAssociatedObject(self, @selector(codexSelectedItems));
    if (!items) {
        items = [NSMutableArray array];
        self.codexSelectedItems = items;
    }
    return items;
}

- (void)setCodexSelectedItems:(NSMutableArray<LookinDisplayItem *> *)codexSelectedItems {
    objc_setAssociatedObject(self, @selector(codexSelectedItems), codexSelectedItems, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (NSMutableArray<NSDictionary *> *)pendingCodexEdits {
    NSMutableArray *edits = objc_getAssociatedObject(self, @selector(pendingCodexEdits));
    if (!edits) {
        edits = [NSMutableArray array];
        self.pendingCodexEdits = edits;
    }
    return edits;
}

- (void)setPendingCodexEdits:(NSMutableArray<NSDictionary *> *)pendingCodexEdits {
    objc_setAssociatedObject(self, @selector(pendingCodexEdits), pendingCodexEdits, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (NSMutableArray<NSView *> *)codexBadgeViews {
    NSMutableArray *views = objc_getAssociatedObject(self, @selector(codexBadgeViews));
    if (!views) {
        views = [NSMutableArray array];
        self.codexBadgeViews = views;
    }
    return views;
}

- (void)setCodexBadgeViews:(NSMutableArray<NSView *> *)codexBadgeViews {
    objc_setAssociatedObject(self, @selector(codexBadgeViews), codexBadgeViews, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (NSMutableArray<NSView *> *)codexMentionBadgeViews {
    NSMutableArray *views = objc_getAssociatedObject(self, @selector(codexMentionBadgeViews));
    if (!views) {
        views = [NSMutableArray array];
        self.codexMentionBadgeViews = views;
    }
    return views;
}

- (void)setCodexMentionBadgeViews:(NSMutableArray<NSView *> *)codexMentionBadgeViews {
    objc_setAssociatedObject(self, @selector(codexMentionBadgeViews), codexMentionBadgeViews, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (NSWindow *)codexProgressWindow {
    return objc_getAssociatedObject(self, @selector(codexProgressWindow));
}

- (void)setCodexProgressWindow:(NSWindow *)codexProgressWindow {
    objc_setAssociatedObject(self, @selector(codexProgressWindow), codexProgressWindow, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (NSPanel *)codexEditorPanel {
    return objc_getAssociatedObject(self, @selector(codexEditorPanel));
}

- (void)setCodexEditorPanel:(NSPanel *)codexEditorPanel {
    objc_setAssociatedObject(self, @selector(codexEditorPanel), codexEditorPanel, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (NSTextView *)codexEditorTextView {
    return objc_getAssociatedObject(self, @selector(codexEditorTextView));
}

- (void)setCodexEditorTextView:(NSTextView *)codexEditorTextView {
    objc_setAssociatedObject(self, @selector(codexEditorTextView), codexEditorTextView, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (NSTextView *)codexEditorInputTextView {
    return objc_getAssociatedObject(self, @selector(codexEditorInputTextView));
}

- (void)setCodexEditorInputTextView:(NSTextView *)codexEditorInputTextView {
    objc_setAssociatedObject(self, @selector(codexEditorInputTextView), codexEditorInputTextView, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (NSTextField *)codexEditorTargetLabel {
    return objc_getAssociatedObject(self, @selector(codexEditorTargetLabel));
}

- (void)setCodexEditorTargetLabel:(NSTextField *)codexEditorTargetLabel {
    objc_setAssociatedObject(self, @selector(codexEditorTargetLabel), codexEditorTargetLabel, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (NSButton *)codexEditorExecuteButton {
    return objc_getAssociatedObject(self, @selector(codexEditorExecuteButton));
}

- (void)setCodexEditorExecuteButton:(NSButton *)codexEditorExecuteButton {
    objc_setAssociatedObject(self, @selector(codexEditorExecuteButton), codexEditorExecuteButton, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (NSButton *)codexEditorStopButton {
    return objc_getAssociatedObject(self, @selector(codexEditorStopButton));
}

- (void)setCodexEditorStopButton:(NSButton *)codexEditorStopButton {
    objc_setAssociatedObject(self, @selector(codexEditorStopButton), codexEditorStopButton, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (NSTextField *)codexEditorStatusLabel {
    return objc_getAssociatedObject(self, @selector(codexEditorStatusLabel));
}

- (void)setCodexEditorStatusLabel:(NSTextField *)codexEditorStatusLabel {
    objc_setAssociatedObject(self, @selector(codexEditorStatusLabel), codexEditorStatusLabel, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (NSProgressIndicator *)codexEditorProgressIndicator {
    return objc_getAssociatedObject(self, @selector(codexEditorProgressIndicator));
}

- (void)setCodexEditorProgressIndicator:(NSProgressIndicator *)codexEditorProgressIndicator {
    objc_setAssociatedObject(self, @selector(codexEditorProgressIndicator), codexEditorProgressIndicator, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (NSTask *)codexRunningTask {
    return objc_getAssociatedObject(self, @selector(codexRunningTask));
}

- (void)setCodexRunningTask:(NSTask *)codexRunningTask {
    objc_setAssociatedObject(self, @selector(codexRunningTask), codexRunningTask, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (NSArray<LookinDisplayItem *> *)codexEditorCurrentItems {
    return objc_getAssociatedObject(self, @selector(codexEditorCurrentItems));
}

- (void)setCodexEditorCurrentItems:(NSArray<LookinDisplayItem *> *)codexEditorCurrentItems {
    objc_setAssociatedObject(self, @selector(codexEditorCurrentItems), codexEditorCurrentItems, OBJC_ASSOCIATION_COPY_NONATOMIC);
}

- (NSMutableArray<LookinDisplayItem *> *)codexEditorMentionedItems {
    NSMutableArray *items = objc_getAssociatedObject(self, @selector(codexEditorMentionedItems));
    if (!items) {
        items = [NSMutableArray array];
        self.codexEditorMentionedItems = items;
    }
    return items;
}

- (void)setCodexEditorMentionedItems:(NSMutableArray<LookinDisplayItem *> *)codexEditorMentionedItems {
    objc_setAssociatedObject(self, @selector(codexEditorMentionedItems), codexEditorMentionedItems, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (id)codexEditorKeyDownMonitor {
    return objc_getAssociatedObject(self, @selector(codexEditorKeyDownMonitor));
}

- (void)setCodexEditorKeyDownMonitor:(id)codexEditorKeyDownMonitor {
    objc_setAssociatedObject(self, @selector(codexEditorKeyDownMonitor), codexEditorKeyDownMonitor, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (BOOL)codexEditorIsRunning {
    return [objc_getAssociatedObject(self, @selector(codexEditorIsRunning)) boolValue];
}

- (void)setCodexEditorIsRunning:(BOOL)codexEditorIsRunning {
    objc_setAssociatedObject(self, @selector(codexEditorIsRunning), @(codexEditorIsRunning), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (BOOL)codexEditorDidRequestStop {
    return [objc_getAssociatedObject(self, @selector(codexEditorDidRequestStop)) boolValue];
}

- (void)setCodexEditorDidRequestStop:(BOOL)codexEditorDidRequestStop {
    objc_setAssociatedObject(self, @selector(codexEditorDidRequestStop), @(codexEditorDidRequestStop), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

#pragma mark - Public Hooks

- (void)lk_codexVisualEditDidInitialize {
    self.codexSelectedItems = [NSMutableArray array];
    self.pendingCodexEdits = [NSMutableArray array];
    self.codexBadgeViews = [NSMutableArray array];
    self.codexMentionBadgeViews = [NSMutableArray array];
    self.codexEditorMentionedItems = [NSMutableArray array];
    
    @weakify(self);
    [[NSNotificationCenter defaultCenter] addObserverForName:LKShowCodexEditorNotificationName object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification * _Nonnull note) {
        @strongify(self);
        [self _showCodexEditorForItems:[self _codexTargetItemsForCurrentItem:self.dataSource.selectedItem] focusInput:YES];
    }];
    
    [[NSNotificationCenter defaultCenter] addObserverForName:LKAddCodexItemToSessionNotificationName object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification * _Nonnull note) {
        @strongify(self);
        LookinDisplayItem *item = [note.object isKindOfClass:[LookinDisplayItem class]] ? note.object : nil;
        [self _addItemToCodexSession:item badgePoint:[self _codexBadgePointForItem:item]];
    }];
}

- (void)lk_codexVisualEditDidDealloc {
    if (self.codexRunningTask.isRunning) {
        self.codexEditorDidRequestStop = YES;
        [self _terminateCodexTask:self.codexRunningTask];
    }
    if (self.codexEditorKeyDownMonitor) {
        [NSEvent removeMonitor:self.codexEditorKeyDownMonitor];
        self.codexEditorKeyDownMonitor = nil;
    }
}

- (void)lk_codexVisualEditSelectedItemDidChange:(LookinDisplayItem *)item {
    [self _updateCodexEditorTargetWithItem:item];
}

- (void)lk_codexVisualEditAddPreviewMenuItemsForDisplayItem:(LookinDisplayItem *)displayItem toMenu:(NSMenu *)menu {
    if (!displayItem || displayItem.isUserCustom) {
        return;
    }
    [menu addItem:({
        NSMenuItem *item = [NSMenuItem new];
        item.target = self;
        item.action = @selector(_handleAddToCodexSession:);
        item.title = NSLocalizedString(@"Add to Codex Session", nil);
        item;
    })];
    [menu addItem:[NSMenuItem separatorItem]];
}

- (void)lk_codexVisualEditScheduleMentionBadgeLayout {
    [self _scheduleCodexMentionBadgeLayout];
}

- (void)lk_codexVisualEditLayoutMentionBadges {
    [self _layoutCodexMentionBadges];
}

#pragma mark - Codex Visual Edit

- (void)_handleEditWithCodex:(NSMenuItem *)menuItem {
    LookinDisplayItem *item = self.rightClickingDisplayItem;
    if (!item) {
        return;
    }
    
    if (self.dataSource.selectedItem != item) {
        self.dataSource.selectedItem = item;
    }
    [self _showCodexEditorForItems:[self _codexTargetItemsForCurrentItem:item] focusInput:YES];
}

- (void)_handleAddToCodexSession:(NSMenuItem *)menuItem {
    LookinDisplayItem *item = self.rightClickingDisplayItem;
    if (!item) {
        return;
    }
    [self _addItemToCodexSession:item badgePoint:self.rightClickingPointInPreview];
}

- (void)_addItemToCodexSession:(LookinDisplayItem *)item badgePoint:(NSPoint)badgePoint {
    if (!item) {
        return;
    }
    
    if (self.dataSource.selectedItem != item) {
        self.dataSource.selectedItem = item;
    }
    [self _showCodexEditorForItems:@[item] focusInput:YES];
    BOOL didAddMention = [self _indexOfCodexMentionedItem:item] == NSNotFound;
    if (didAddMention) {
        [self.codexEditorMentionedItems addObject:item];
        NSString *mention = [NSString stringWithFormat:@"@%@ ", [self _codexMentionTitleForItem:item]];
        NSMutableString *input = [NSMutableString stringWithString:self.codexEditorInputTextView.string ?: @""];
        if (input.length && ![input hasSuffix:@" "] && ![input hasSuffix:@"\n"]) {
            [input appendString:@" "];
        }
        [input appendString:mention];
        self.codexEditorInputTextView.string = input;
        NSView *badge = [self _addCodexBadgeWithText:[NSString stringWithFormat:@"@%@", [self _codexMentionTitleForItem:item]] atPoint:badgePoint];
        if (badge) {
            [self.codexMentionBadgeViews addObject:badge];
            [self _layoutCodexMentionBadges];
        }
    }
    [self _refreshCodexEditorContent];
    [self.codexEditorPanel makeFirstResponder:self.codexEditorInputTextView];
}

- (void)_handleToggleCodexSelection:(NSMenuItem *)menuItem {
    LookinDisplayItem *item = self.rightClickingDisplayItem;
    if (!item) {
        return;
    }
    NSUInteger idx = [self _indexOfCodexSelectedItem:item];
    if (idx == NSNotFound) {
        [self.codexSelectedItems addObject:item];
        [self _addCodexBadgeWithText:[NSString stringWithFormat:@"Selected %@", @(self.codexSelectedItems.count)] atPoint:self.rightClickingPointInPreview];
    } else {
        [self.codexSelectedItems removeObjectAtIndex:idx];
    }
    [self _updateCodexEditorTargetWithItem:item];
}

- (void)_handleClearCodexSelection:(NSMenuItem *)menuItem {
    [self.codexSelectedItems removeAllObjects];
    [self _updateCodexEditorTargetWithItem:self.dataSource.selectedItem];
}

- (void)_handleClearPendingCodexEdits:(NSMenuItem *)menuItem {
    [self.pendingCodexEdits removeAllObjects];
    [self _clearCodexBadges];
}

- (void)_handleShowPendingCodexEdits:(NSMenuItem *)menuItem {
    [self _showCodexEditorForItems:[self _codexTargetItemsForCurrentItem:self.rightClickingDisplayItem] focusInput:NO];
}

- (void)_handleRunPendingCodexEdits:(NSMenuItem *)menuItem {
    if (self.codexEditorIsRunning) {
        [self _showCodexEditorForItems:[self _codexTargetItemsForCurrentItem:self.rightClickingDisplayItem ?: self.dataSource.selectedItem] focusInput:NO];
        [self _setCodexEditorRunning:YES statusText:NSLocalizedString(@"执行中，请等待当前 Codex 任务完成...", nil)];
        return;
    }
    if (!self.pendingCodexEdits.count) {
        AlertErrorText(NSLocalizedString(@"No pending Codex edits.", nil), @"", self.view.window);
        return;
    }
    [self _prepareCodexProjectPathWithCompletion:^(NSString *projectPath) {
        if (!projectPath.length) {
            return;
        }
        [self _runPendingCodexEditsWithProjectPath:projectPath];
    }];
}

- (void)_showCodexEditorForItems:(NSArray<LookinDisplayItem *> *)items focusInput:(BOOL)focusInput {
    self.codexEditorCurrentItems = items ?: @[];
    if (!self.codexEditorPanel) {
        [self _buildCodexEditorPanel];
    }
    [self _refreshCodexEditorContent];
    [self.codexEditorPanel makeKeyAndOrderFront:nil];
    if (focusInput) {
        [self.codexEditorPanel makeFirstResponder:self.codexEditorInputTextView];
    }
}

- (void)_buildCodexEditorPanel {
    NSRect frame = NSMakeRect(0, 0, 860, 620);
    NSPanel *panel = [[NSPanel alloc] initWithContentRect:frame
                                                styleMask:NSWindowStyleMaskTitled|NSWindowStyleMaskClosable|NSWindowStyleMaskResizable|NSWindowStyleMaskUtilityWindow
                                                  backing:NSBackingStoreBuffered
                                                    defer:NO];
    panel.title = NSLocalizedString(@"LookIn Codex Visual Edits", nil);
    panel.floatingPanel = NO;
    panel.level = NSNormalWindowLevel;
    panel.hidesOnDeactivate = NO;
    panel.releasedWhenClosed = NO;
    panel.collectionBehavior = NSWindowCollectionBehaviorFullScreenAuxiliary;
    [panel center];
    
    NSView *contentView = [[NSView alloc] initWithFrame:frame];
    contentView.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    panel.contentView = contentView;
    
    NSTextField *targetLabel = [NSTextField labelWithString:@""];
    targetLabel.frame = NSMakeRect(16, frame.size.height - 56, frame.size.width - 188, 40);
    targetLabel.autoresizingMask = NSViewWidthSizable | NSViewMinYMargin;
    targetLabel.lineBreakMode = NSLineBreakByTruncatingMiddle;
    targetLabel.font = [NSFont systemFontOfSize:12 weight:NSFontWeightMedium];
    [contentView addSubview:targetLabel];
    self.codexEditorTargetLabel = targetLabel;
    
    NSButton *projectButton = [NSButton buttonWithTitle:NSLocalizedString(@"Switch Source", nil) target:self action:@selector(_handleCodexEditorSwitchProject:)];
    projectButton.frame = NSMakeRect(frame.size.width - 156, frame.size.height - 46, 140, 28);
    projectButton.autoresizingMask = NSViewMinXMargin | NSViewMinYMargin;
    [contentView addSubview:projectButton];
    
    NSScrollView *scrollView = [[NSScrollView alloc] initWithFrame:NSMakeRect(16, 188, frame.size.width - 32, frame.size.height - 252)];
    scrollView.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    scrollView.hasVerticalScroller = YES;
    NSTextView *textView = [[NSTextView alloc] initWithFrame:scrollView.bounds];
    textView.editable = NO;
    textView.selectable = YES;
    textView.delegate = self;
    textView.font = [NSFont systemFontOfSize:13 weight:NSFontWeightRegular];
    textView.drawsBackground = YES;
    textView.backgroundColor = [NSColor colorWithCalibratedWhite:.07 alpha:1];
    textView.textColor = [NSColor colorWithCalibratedWhite:.92 alpha:1];
    textView.textContainerInset = NSMakeSize(14, 14);
    scrollView.documentView = textView;
    [contentView addSubview:scrollView];
    self.codexEditorTextView = textView;
    
    NSScrollView *inputScrollView = [[NSScrollView alloc] initWithFrame:NSMakeRect(16, 76, frame.size.width - 32, 96)];
    inputScrollView.autoresizingMask = NSViewWidthSizable | NSViewMinYMargin;
    inputScrollView.hasVerticalScroller = YES;
    inputScrollView.borderType = NSBezelBorder;
    NSTextView *inputTextView = [[NSTextView alloc] initWithFrame:inputScrollView.bounds];
    inputTextView.minSize = NSMakeSize(0, 96);
    inputTextView.maxSize = NSMakeSize(CGFLOAT_MAX, CGFLOAT_MAX);
    inputTextView.verticallyResizable = YES;
    inputTextView.horizontallyResizable = NO;
    inputTextView.autoresizingMask = NSViewWidthSizable;
    inputTextView.richText = NO;
    inputTextView.importsGraphics = NO;
    inputTextView.font = [NSFont systemFontOfSize:13 weight:NSFontWeightRegular];
    inputTextView.textColor = NSColor.labelColor;
    inputTextView.textContainerInset = NSMakeSize(8, 8);
    inputTextView.textContainer.widthTracksTextView = YES;
    inputTextView.delegate = self;
    inputScrollView.documentView = inputTextView;
    [contentView addSubview:inputScrollView];
    self.codexEditorInputTextView = inputTextView;
    
    NSButton *clearButton = [NSButton buttonWithTitle:NSLocalizedString(@"Clear All", nil) target:self action:@selector(_handleCodexEditorClear:)];
    clearButton.frame = NSMakeRect(16, 28, 116, 30);
    clearButton.autoresizingMask = NSViewMaxXMargin | NSViewMinYMargin;
    [contentView addSubview:clearButton];
    
    NSButton *executeButton = [NSButton buttonWithTitle:NSLocalizedString(@"立即执行", nil) target:self action:@selector(_handleCodexEditorRunCLI:)];
    executeButton.frame = NSMakeRect(frame.size.width - 156, 20, 140, 44);
    executeButton.autoresizingMask = NSViewMinXMargin | NSViewMinYMargin;
    [contentView addSubview:executeButton];
    self.codexEditorExecuteButton = executeButton;
    
    NSButton *stopButton = [NSButton buttonWithTitle:NSLocalizedString(@"停止", nil) target:self action:@selector(_handleCodexEditorStopCLI:)];
    stopButton.frame = NSMakeRect(frame.size.width - 264, 20, 96, 44);
    stopButton.autoresizingMask = NSViewMinXMargin | NSViewMinYMargin;
    stopButton.enabled = NO;
    [contentView addSubview:stopButton];
    self.codexEditorStopButton = stopButton;
    
    NSButton *copyButton = [NSButton buttonWithTitle:NSLocalizedString(@"复制", nil) target:self action:@selector(_handleCodexEditorCopyPrompt:)];
    copyButton.frame = NSMakeRect(frame.size.width - 404, 20, 128, 44);
    copyButton.autoresizingMask = NSViewMinXMargin | NSViewMinYMargin;
    [contentView addSubview:copyButton];
    
    NSProgressIndicator *runningIndicator = [[NSProgressIndicator alloc] initWithFrame:NSMakeRect(148, 34, 18, 18)];
    runningIndicator.style = NSProgressIndicatorStyleSpinning;
    runningIndicator.controlSize = NSControlSizeSmall;
    runningIndicator.displayedWhenStopped = NO;
    runningIndicator.hidden = YES;
    runningIndicator.autoresizingMask = NSViewMaxXMargin | NSViewMinYMargin;
    [contentView addSubview:runningIndicator];
    self.codexEditorProgressIndicator = runningIndicator;
    
    NSTextField *statusLabel = [NSTextField labelWithString:@""];
    statusLabel.frame = NSMakeRect(172, 34, frame.size.width - 592, 18);
    statusLabel.autoresizingMask = NSViewWidthSizable | NSViewMinYMargin;
    statusLabel.font = [NSFont systemFontOfSize:12 weight:NSFontWeightMedium];
    statusLabel.textColor = [NSColor colorWithCalibratedRed:.36 green:.72 blue:1 alpha:1];
    statusLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    [contentView addSubview:statusLabel];
    self.codexEditorStatusLabel = statusLabel;
    
    @weakify(self);
    self.codexEditorKeyDownMonitor = [NSEvent addLocalMonitorForEventsMatchingMask:NSEventMaskKeyDown handler:^NSEvent * _Nullable(NSEvent * _Nonnull event) {
        @strongify(self);
        if (event.window != self.codexEditorPanel || self.codexEditorPanel.firstResponder != self.codexEditorInputTextView) {
            return event;
        }
        BOOL isReturn = event.keyCode == 36 || event.keyCode == 76 || [event.charactersIgnoringModifiers isEqualToString:@"\r"] || [event.charactersIgnoringModifiers isEqualToString:@"\n"];
        if (!isReturn) {
            return event;
        }
        if ([self.codexEditorInputTextView hasMarkedText]) {
            return event;
        }
        if (event.modifierFlags & NSEventModifierFlagShift) {
            [self.codexEditorInputTextView insertNewline:nil];
            return nil;
        }
        NSString *draft = [self.codexEditorInputTextView.string stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (draft.length) {
            [self _handleCodexEditorAddEdit:nil];
        } else {
            [self _handleCodexEditorRunCLI:nil];
        }
        return nil;
    }];
    
    self.codexEditorPanel = panel;
}

- (void)_refreshCodexEditorContent {
    self.codexEditorTargetLabel.stringValue = [self _codexEditorTargetSummary];
    [self.codexEditorTextView.textStorage setAttributedString:[self _codexEditorDisplayAttributedText]];
    [self.codexEditorTextView scrollRangeToVisible:NSMakeRange(self.codexEditorTextView.string.length, 0)];
}

- (void)textDidChange:(NSNotification *)notification {
    if (notification.object != self.codexEditorInputTextView) {
        return;
    }
    [self _syncCodexMentionsWithInputText];
}

- (BOOL)textView:(NSTextView *)textView clickedOnLink:(id)link atIndex:(NSUInteger)charIndex {
    if (textView != self.codexEditorTextView) {
        return NO;
    }
    NSString *linkText = [link isKindOfClass:[NSURL class]] ? [(NSURL *)link absoluteString] : ([link isKindOfClass:[NSString class]] ? link : nil);
    NSString *prefix = @"lookin-codex-edit://";
    if (![linkText hasPrefix:prefix]) {
        return NO;
    }
    NSUInteger editIndex = [[linkText substringFromIndex:prefix.length] integerValue];
    [self _editPendingCodexEditAtIndex:editIndex];
    return YES;
}

- (void)_syncCodexMentionsWithInputText {
    if (!self.codexEditorMentionedItems.count) {
        return;
    }
    
    NSString *input = self.codexEditorInputTextView.string ?: @"";
    NSMutableIndexSet *removedIndexes = [NSMutableIndexSet indexSet];
    [self.codexEditorMentionedItems enumerateObjectsUsingBlock:^(LookinDisplayItem *item, NSUInteger idx, BOOL *stop) {
        NSString *mention = [NSString stringWithFormat:@"@%@", [self _codexMentionTitleForItem:item]];
        if ([input rangeOfString:mention].location == NSNotFound) {
            [removedIndexes addIndex:idx];
        }
    }];
    if (!removedIndexes.count) {
        return;
    }
    
    [self.codexEditorMentionedItems removeObjectsAtIndexes:removedIndexes];
    [self _removeCodexMentionBadgesAtIndexes:removedIndexes];
    [self _refreshCodexEditorContent];
}

- (NSString *)_codexEditorTargetSummary {
    NSArray<LookinDisplayItem *> *items = self.codexEditorCurrentItems;
    if (!items.count) {
        return NSLocalizedString(@"No control selected. Select a control in the preview or add controls to Codex Selection.", nil);
    }
    NSMutableArray<NSString *> *titles = [NSMutableArray array];
    [items enumerateObjectsUsingBlock:^(LookinDisplayItem *item, NSUInteger idx, BOOL *stop) {
        NSString *title = item.title ?: @"";
        NSString *subtitle = item.subtitle ?: @"";
        NSString *text = subtitle.length ? [NSString stringWithFormat:@"%@ (%@)", title, subtitle] : title;
        [titles addObject:text];
    }];
    return [NSString stringWithFormat:NSLocalizedString(@"Current target(s): %@", nil), [titles componentsJoinedByString:@"  |  "]];
}

- (NSAttributedString *)_codexEditorDisplayAttributedText {
    NSMutableAttributedString *text = [NSMutableAttributedString new];
    NSDictionary *titleAttrs = @{
        NSForegroundColorAttributeName: [NSColor colorWithCalibratedWhite:.96 alpha:1],
        NSFontAttributeName: [NSFont systemFontOfSize:15 weight:NSFontWeightSemibold]
    };
    NSDictionary *metaAttrs = @{
        NSForegroundColorAttributeName: [NSColor colorWithCalibratedWhite:.7 alpha:1],
        NSFontAttributeName: [NSFont systemFontOfSize:12 weight:NSFontWeightRegular]
    };
    NSDictionary *bubbleAttrs = @{
        NSForegroundColorAttributeName: [NSColor colorWithCalibratedWhite:.98 alpha:1],
        NSBackgroundColorAttributeName: [NSColor colorWithCalibratedRed:.13 green:.27 blue:.36 alpha:1],
        NSFontAttributeName: [NSFont systemFontOfSize:13 weight:NSFontWeightRegular]
    };
    NSDictionary *codeAttrs = @{
        NSForegroundColorAttributeName: [NSColor colorWithCalibratedWhite:.88 alpha:1],
        NSFontAttributeName: [NSFont monospacedSystemFontOfSize:12 weight:NSFontWeightRegular]
    };
    
    [text appendAttributedString:[[NSAttributedString alloc] initWithString:@"LookIn Codex Visual Edit Session\n" attributes:titleAttrs]];
    [text appendAttributedString:[[NSAttributedString alloc] initWithString:[[self _codexEditorTargetSummary] stringByAppendingString:@"\n"] attributes:metaAttrs]];
    if (self.codexEditorMentionedItems.count) {
        NSMutableArray<NSString *> *mentions = [NSMutableArray array];
        [self.codexEditorMentionedItems enumerateObjectsUsingBlock:^(LookinDisplayItem *item, NSUInteger idx, BOOL *stop) {
            [mentions addObject:[NSString stringWithFormat:@"@%@", [self _codexMentionTitleForItem:item]]];
        }];
        NSString *mentionLine = [NSString stringWithFormat:NSLocalizedString(@"Mentioned: %@\n", nil), [mentions componentsJoinedByString:@"  "]];
        [text appendAttributedString:[[NSAttributedString alloc] initWithString:mentionLine attributes:metaAttrs]];
    }
    [text appendAttributedString:[[NSAttributedString alloc] initWithString:@"\n" attributes:metaAttrs]];
    
    if (!self.pendingCodexEdits.count) {
        [text appendAttributedString:[[NSAttributedString alloc] initWithString:NSLocalizedString(@"No edit messages yet. Right-click controls to add @mentions, then type a request and press Enter.\n", nil) attributes:metaAttrs]];
        return text.copy;
    }
    [self.pendingCodexEdits enumerateObjectsUsingBlock:^(NSDictionary *edit, NSUInteger idx, BOOL *stop) {
        NSString *request = [NSString stringWithFormat:@"  %@  \n", edit[@"request"] ?: @""];
        NSMutableAttributedString *header = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:NSLocalizedString(@"You · Edit %@   ", nil), @(idx + 1)] attributes:metaAttrs];
        NSDictionary *editLinkAttrs = @{
            NSForegroundColorAttributeName: [NSColor colorWithCalibratedRed:.36 green:.72 blue:1 alpha:1],
            NSFontAttributeName: [NSFont systemFontOfSize:12 weight:NSFontWeightMedium],
            NSLinkAttributeName: [NSString stringWithFormat:@"lookin-codex-edit://%@", @(idx)]
        };
        [header appendAttributedString:[[NSAttributedString alloc] initWithString:NSLocalizedString(@"修改", nil) attributes:editLinkAttrs]];
        [header appendAttributedString:[[NSAttributedString alloc] initWithString:@"\n" attributes:metaAttrs]];
        [text appendAttributedString:header];
        [text appendAttributedString:[[NSAttributedString alloc] initWithString:request attributes:bubbleAttrs]];
        NSArray *targets = edit[@"targets"];
        [text appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:NSLocalizedString(@"\nTargets: %@\n", nil), @(targets.count)] attributes:metaAttrs]];
        [targets enumerateObjectsUsingBlock:^(NSDictionary *target, NSUInteger targetIdx, BOOL *stopTarget) {
            NSDictionary *displayingObject = target[@"displayingObject"];
            NSArray *ivarTraces = target[@"ivarTraces"];
            NSMutableString *targetLine = [NSMutableString stringWithFormat:@"  %@. %@ / %@\n", @(targetIdx + 1), target[@"mentionTitle"] ?: target[@"title"] ?: @"", target[@"subtitle"] ?: @""];
            [targetLine appendFormat:@"     location: %@\n", [self _codexLocationDescriptionForTargetContext:target]];
            [targetLine appendFormat:@"     class: %@\n", displayingObject[@"completedClassName"] ?: displayingObject[@"rawClassName"] ?: @""];
            if (ivarTraces.count) {
                NSMutableArray *ivarNames = [NSMutableArray array];
                [ivarTraces enumerateObjectsUsingBlock:^(NSDictionary *trace, NSUInteger traceIdx, BOOL *stopTrace) {
                    NSString *ivarName = trace[@"ivarName"];
                    if (ivarName.length) {
                        [ivarNames addObject:ivarName];
                    }
                }];
                [targetLine appendFormat:@"     ivars: %@\n", [ivarNames componentsJoinedByString:@", "]];
            }
            [text appendAttributedString:[[NSAttributedString alloc] initWithString:targetLine attributes:codeAttrs]];
        }];
        [text appendAttributedString:[[NSAttributedString alloc] initWithString:@"\n" attributes:metaAttrs]];
    }];
    return text.copy;
}

- (void)_handleCodexEditorAddEdit:(NSButton *)button {
    NSString *request = [self.codexEditorInputTextView.string stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (!request.length) {
        AlertErrorText(NSLocalizedString(@"Content is empty.", nil), @"", self.codexEditorPanel ?: self.view.window);
        return;
    }
    NSArray<LookinDisplayItem *> *items = self.codexEditorMentionedItems.count ? self.codexEditorMentionedItems.copy : (self.codexEditorCurrentItems.count ? self.codexEditorCurrentItems : [self _codexTargetItemsForCurrentItem:self.dataSource.selectedItem]);
    if (!items.count) {
        AlertErrorText(NSLocalizedString(@"No control selected.", nil), @"", self.codexEditorPanel ?: self.view.window);
        return;
    }
    [self _addPendingCodexEditWithItems:items request:request projectPath:nil];
    self.codexEditorInputTextView.string = @"";
    [self.codexEditorMentionedItems removeAllObjects];
    [self _refreshCodexEditorContent];
    [self.codexEditorPanel makeFirstResponder:self.codexEditorInputTextView];
}

- (void)_handleCodexEditorCopyPrompt:(NSButton *)button {
    NSString *draft = [self.codexEditorInputTextView.string stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (draft.length) {
        [self _handleCodexEditorAddEdit:nil];
    }
    if (!self.pendingCodexEdits.count) {
        AlertErrorText(NSLocalizedString(@"No pending Codex edits.", nil), @"", self.codexEditorPanel ?: self.view.window);
        return;
    }
    [self _prepareCodexProjectPathWithCompletion:^(NSString *projectPath) {
        if (!projectPath.length) {
            return;
        }
        NSString *prompt = [self _codexClipboardPromptWithProjectPath:projectPath];
        NSPasteboard *pasteboard = [NSPasteboard generalPasteboard];
        [pasteboard clearContents];
        [pasteboard setString:prompt forType:NSPasteboardTypeString];
        [self _refreshCodexEditorContent];
        [self _appendCodexProgressText:NSLocalizedString(@"\nPrompt copied to clipboard.\n", nil) toTextView:self.codexEditorTextView];
    }];
}

- (void)_handleCodexEditorRunCLI:(NSButton *)button {
    if (self.codexEditorIsRunning) {
        return;
    }
    NSString *draft = [self.codexEditorInputTextView.string stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (draft.length) {
        [self _handleCodexEditorAddEdit:nil];
    }
    [self _handleRunPendingCodexEdits:nil];
}

- (void)_handleCodexEditorStopCLI:(NSButton *)button {
    NSTask *task = self.codexRunningTask;
    if (!self.codexEditorIsRunning || !task) {
        return;
    }
    
    self.codexEditorDidRequestStop = YES;
    [self _setCodexEditorRunning:YES statusText:NSLocalizedString(@"正在停止 Codex 任务...", nil)];
    [self _appendCodexProgressText:NSLocalizedString(@"\n已请求停止，正在等待 Codex 任务结束...\n", nil)
                             color:[NSColor colorWithCalibratedWhite:.72 alpha:1]
                        toTextView:self.codexEditorTextView];
    if (task.isRunning) {
        [self _terminateCodexTask:task];
    }
}

- (NSArray<NSNumber *> *)_codexChildProcessIDsForParentPID:(int)parentPID {
    if (parentPID <= 0) {
        return @[];
    }
    
    NSPipe *pipe = [NSPipe pipe];
    NSTask *task = [NSTask new];
    task.launchPath = @"/usr/bin/pgrep";
    task.arguments = @[@"-P", [NSString stringWithFormat:@"%d", parentPID]];
    task.standardOutput = pipe;
    task.standardError = [NSPipe pipe];
    
    @try {
        [task launch];
        [task waitUntilExit];
    } @catch (__unused NSException *exception) {
        return @[];
    }
    
    NSData *data = [[pipe fileHandleForReading] readDataToEndOfFile];
    NSString *output = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding] ?: @"";
    NSMutableArray<NSNumber *> *pids = [NSMutableArray array];
    for (NSString *line in [output componentsSeparatedByCharactersInSet:[NSCharacterSet newlineCharacterSet]]) {
        NSInteger pid = [line integerValue];
        if (pid > 0) {
            [pids addObject:@(pid)];
        }
    }
    return pids;
}

- (void)_collectCodexDescendantPIDsForParentPID:(int)parentPID intoSet:(NSMutableSet<NSNumber *> *)result {
    for (NSNumber *pidNumber in [self _codexChildProcessIDsForParentPID:parentPID]) {
        if ([result containsObject:pidNumber]) {
            continue;
        }
        [result addObject:pidNumber];
        [self _collectCodexDescendantPIDsForParentPID:pidNumber.intValue intoSet:result];
    }
}

- (void)_terminateCodexTask:(NSTask *)task {
    if (!task) {
        return;
    }
    
    int parentPID = task.processIdentifier;
    NSMutableSet<NSNumber *> *descendantPIDs = [NSMutableSet set];
    [self _collectCodexDescendantPIDsForParentPID:parentPID intoSet:descendantPIDs];
    for (NSNumber *pidNumber in descendantPIDs) {
        kill(pidNumber.intValue, SIGTERM);
    }
    if (task.isRunning) {
        [task terminate];
    }
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        if (!task.isRunning) {
            return;
        }
        NSMutableSet<NSNumber *> *remainingPIDs = [NSMutableSet set];
        [self _collectCodexDescendantPIDsForParentPID:parentPID intoSet:remainingPIDs];
        for (NSNumber *pidNumber in remainingPIDs) {
            kill(pidNumber.intValue, SIGKILL);
        }
        kill(parentPID, SIGKILL);
    });
}

- (void)_handleCodexEditorClear:(NSButton *)button {
    [self.pendingCodexEdits removeAllObjects];
    [self.codexEditorMentionedItems removeAllObjects];
    self.codexEditorInputTextView.string = @"";
    [self _clearCodexBadges];
    [self _refreshCodexEditorContent];
}

- (void)_editPendingCodexEditAtIndex:(NSUInteger)editIndex {
    if (editIndex >= self.pendingCodexEdits.count) {
        return;
    }
    
    NSDictionary *edit = self.pendingCodexEdits[editIndex];
    NSArray<NSDictionary *> *targets = [edit[@"targets"] isKindOfClass:[NSArray class]] ? edit[@"targets"] : @[];
    NSArray<LookinDisplayItem *> *items = [self _codexItemsFromTargetContexts:targets];
    NSString *request = edit[@"request"] ?: @"";
    
    [self.pendingCodexEdits removeObjectAtIndex:editIndex];
    [self.codexEditorMentionedItems removeAllObjects];
    [self _clearCodexBadges];
    
    NSMutableArray<NSString *> *mentions = [NSMutableArray array];
    [items enumerateObjectsUsingBlock:^(LookinDisplayItem *item, NSUInteger idx, BOOL *stop) {
        [self.codexEditorMentionedItems addObject:item];
        [mentions addObject:[NSString stringWithFormat:@"@%@", [self _codexMentionTitleForItem:item]]];
        NSView *badge = [self _addCodexBadgeWithText:[NSString stringWithFormat:@"@%@", [self _codexMentionTitleForItem:item]] atPoint:[self _codexBadgePointForItem:item]];
        if (badge) {
            [self.codexMentionBadgeViews addObject:badge];
        }
    }];
    
    NSMutableString *input = [NSMutableString string];
    if (mentions.count) {
        [input appendFormat:@"%@ ", [mentions componentsJoinedByString:@" "]];
    }
    [input appendString:request];
    self.codexEditorInputTextView.string = input;
    self.codexEditorCurrentItems = items.count ? items : self.codexEditorCurrentItems;
    [self _layoutCodexMentionBadges];
    [self _refreshCodexEditorContent];
    [self.codexEditorPanel makeFirstResponder:self.codexEditorInputTextView];
}

- (void)_handleCodexEditorSwitchProject:(NSButton *)button {
    [self _showCodexProjectPathChooserWithCompletion:^(NSString *projectPath) {
        if (!projectPath.length) {
            return;
        }
        [self _appendCodexProgressText:[NSString stringWithFormat:NSLocalizedString(@"\nSource project switched to:\n%@\n", nil), projectPath] toTextView:self.codexEditorTextView];
    }];
}

- (void)_updateCodexEditorTargetWithItem:(LookinDisplayItem *)item {
    if (!self.codexEditorPanel.visible) {
        return;
    }
    self.codexEditorCurrentItems = [self _codexTargetItemsForCurrentItem:item];
    [self _refreshCodexEditorContent];
}

- (void)_prepareCodexProjectPathWithCompletion:(void (^)(NSString *projectPath))completion {
    NSString *defaultsKey = [self _codexProjectPathDefaultsKey];
    NSString *savedPath = [[NSUserDefaults standardUserDefaults] stringForKey:defaultsKey];
    BOOL isDirectory = NO;
    if (savedPath.length && [[NSFileManager defaultManager] fileExistsAtPath:savedPath isDirectory:&isDirectory] && isDirectory) {
        completion(savedPath);
        return;
    }
    
    [self _showCodexProjectPathChooserWithCompletion:completion];
}

- (void)_showCodexProjectPathChooserWithCompletion:(void (^)(NSString *projectPath))completion {
    NSString *defaultsKey = [self _codexProjectPathDefaultsKey];
    NSOpenPanel *panel = [NSOpenPanel openPanel];
    panel.canChooseFiles = NO;
    panel.canChooseDirectories = YES;
    panel.allowsMultipleSelection = NO;
    panel.message = NSLocalizedString(@"Choose the local iOS project folder that Codex should edit.", nil);
    NSWindow *parentWindow = self.codexEditorPanel ?: self.view.window;
    [panel beginSheetModalForWindow:parentWindow completionHandler:^(NSModalResponse result) {
        if (result != NSModalResponseOK) {
            completion(nil);
            return;
        }
        NSString *path = panel.URL.path;
        if (path.length) {
            [[NSUserDefaults standardUserDefaults] setObject:path forKey:defaultsKey];
        }
        completion(path);
    }];
}

- (void)_showCodexInputForItems:(NSArray<LookinDisplayItem *> *)items projectPath:(NSString *)projectPath {
    NSAlert *alert = [NSAlert new];
    alert.alertStyle = NSAlertStyleInformational;
    alert.messageText = NSLocalizedString(@"Add Codex edit", nil);
    alert.informativeText = [NSString stringWithFormat:NSLocalizedString(@"Targets: %@ control(s)\nProject: %@", nil), @(items.count), projectPath];
    [alert addButtonWithTitle:NSLocalizedString(@"Add", nil)];
    [alert addButtonWithTitle:NSLocalizedString(@"Cancel", nil)];
    
    NSTextField *inputField = [[NSTextField alloc] initWithFrame:NSMakeRect(0, 0, 520, 28)];
    inputField.placeholderString = NSLocalizedString(@"Describe the change, e.g. change top spacing to 12 and text color to #333333", nil);
    alert.accessoryView = inputField;
    
    [alert beginSheetModalForWindow:self.view.window completionHandler:^(NSModalResponse returnCode) {
        if (returnCode != NSAlertFirstButtonReturn) {
            return;
        }
        NSString *request = inputField.stringValue;
        if (!request.length) {
            AlertErrorText(NSLocalizedString(@"Content is empty.", nil), @"", self.view.window);
            return;
        }
        [self _addPendingCodexEditWithItems:items request:request projectPath:projectPath];
    }];
}

- (void)_addPendingCodexEditWithItems:(NSArray<LookinDisplayItem *> *)items request:(NSString *)request projectPath:(NSString *)projectPath {
    NSMutableArray *targetContexts = [NSMutableArray array];
    [items enumerateObjectsUsingBlock:^(LookinDisplayItem *item, NSUInteger idx, BOOL *stop) {
        [targetContexts addObject:[self _codexSelectedItemContextForItem:item]];
    }];
    
    NSDictionary *edit = @{
        @"request": request ?: @"",
        @"targets": targetContexts.copy,
        @"createdAt": @([[NSDate date] timeIntervalSince1970])
    };
    [self.pendingCodexEdits addObject:edit];
    [self _addCodexBadgeWithText:[NSString stringWithFormat:@"Edit %@: %@", @(self.pendingCodexEdits.count), request] atPoint:self.rightClickingPointInPreview];
}

- (NSArray<LookinDisplayItem *> *)_codexItemsFromTargetContexts:(NSArray<NSDictionary *> *)targets {
    if (!targets.count) {
        return @[];
    }
    
    NSMutableArray<NSNumber *> *targetOids = [NSMutableArray array];
    [targets enumerateObjectsUsingBlock:^(NSDictionary *target, NSUInteger idx, BOOL *stop) {
        NSDictionary *displayingObject = [target[@"displayingObject"] isKindOfClass:[NSDictionary class]] ? target[@"displayingObject"] : nil;
        NSNumber *oid = displayingObject[@"oid"];
        if (oid) {
            [targetOids addObject:oid];
        }
    }];
    
    if (!targetOids.count) {
        return @[];
    }
    
    NSMutableArray<LookinDisplayItem *> *items = [NSMutableArray array];
    [targetOids enumerateObjectsUsingBlock:^(NSNumber *targetOid, NSUInteger idx, BOOL *stop) {
        LookinDisplayItem *matchedItem = [self.dataSource.flatItems lookin_firstFiltered:^BOOL(LookinDisplayItem *item) {
            return item.displayingObject.oid == targetOid.unsignedLongValue;
        }];
        if (matchedItem) {
            [items addObject:matchedItem];
        }
    }];
    return items.copy;
}

- (void)_runPendingCodexEditsWithProjectPath:(NSString *)projectPath {
    NSDictionary *context = [self _compactCodexBatchContextWithProjectPath:projectPath];
    [self _runCodexWithContext:context projectPath:projectPath clearPendingWhenDone:YES];
}

- (NSDictionary *)_codexBatchContextWithProjectPath:(NSString *)projectPath {
    LookinAppInfo *appInfo = self.dataSource.rawHierarchyInfo.appInfo;
    return @{
        @"schema": @"lookin.codex-batch-edit-context.v1",
        @"projectPath": projectPath ?: @"",
        @"app": @{
            @"name": appInfo.appName ?: @"",
            @"bundleIdentifier": appInfo.appBundleIdentifier ?: @"",
            @"device": appInfo.deviceDescription ?: @"",
            @"os": appInfo.osDescription ?: @"",
            @"screen": [self _dictionaryFromRect:CGRectMake(0, 0, appInfo.screenWidth, appInfo.screenHeight)]
        },
        @"edits": self.pendingCodexEdits.copy
    };
}

- (NSDictionary *)_compactCodexBatchContextWithProjectPath:(NSString *)projectPath {
    LookinAppInfo *appInfo = self.dataSource.rawHierarchyInfo.appInfo;
    NSMutableArray *compactEdits = [NSMutableArray array];
    [self.pendingCodexEdits enumerateObjectsUsingBlock:^(NSDictionary *edit, NSUInteger idx, BOOL *stop) {
        NSMutableArray *targets = [NSMutableArray array];
        NSArray *rawTargets = edit[@"targets"];
        [rawTargets enumerateObjectsUsingBlock:^(NSDictionary *target, NSUInteger targetIdx, BOOL *stopTarget) {
            [targets addObject:[self _compactCodexTargetContext:target]];
        }];
        [compactEdits addObject:@{
            @"request": edit[@"request"] ?: @"",
            @"targets": targets.copy
        }];
    }];
    
    return @{
        @"schema": @"lookin.codex-compact-batch-edit-context.v1",
        @"projectPath": projectPath ?: @"",
        @"app": @{
            @"name": appInfo.appName ?: @"",
            @"bundleIdentifier": appInfo.appBundleIdentifier ?: @"",
            @"screen": [self _dictionaryFromRect:CGRectMake(0, 0, appInfo.screenWidth, appInfo.screenHeight)]
        },
        @"edits": compactEdits.copy
    };
}

- (NSDictionary *)_compactCodexTargetContext:(NSDictionary *)target {
    NSDictionary *displayingObject = target[@"displayingObject"];
    NSDictionary *viewControllerObject = target[@"hostViewControllerObject"];
    NSArray *ivarTraces = target[@"ivarTraces"];
    NSArray *hierarchyPath = target[@"hierarchyPath"];
    NSArray *constraints = target[@"constraints"];
    
    return @{
        @"variable": target[@"mentionTitle"] ?: @"",
        @"title": target[@"title"] ?: @"",
        @"subtitle": target[@"subtitle"] ?: @"",
        @"class": [self _codexClassNameFromObjectContext:displayingObject],
        @"viewController": [self _codexClassNameFromObjectContext:viewControllerObject],
        @"ivars": [self _compactIvarNamesFromTraceContexts:ivarTraces],
        @"location": [self _codexLocationDescriptionForTargetContext:target],
        @"frameToRoot": target[@"frameToRoot"] ?: @{},
        @"frame": target[@"frame"] ?: @{},
        @"hierarchyPath": [self _compactHierarchyPathFromContexts:hierarchyPath],
        @"constraints": [self _compactConstraintContexts:constraints]
    };
}

- (NSString *)_codexClassNameFromObjectContext:(NSDictionary *)object {
    return object[@"completedClassName"] ?: object[@"simpleClassName"] ?: object[@"rawClassName"] ?: @"";
}

- (NSArray<NSString *> *)_compactIvarNamesFromTraceContexts:(NSArray<NSDictionary *> *)traces {
    NSMutableArray<NSString *> *names = [NSMutableArray array];
    [traces enumerateObjectsUsingBlock:^(NSDictionary *trace, NSUInteger idx, BOOL *stop) {
        NSString *ivarName = trace[@"ivarName"];
        if (!ivarName.length) {
            return;
        }
        if ([ivarName hasPrefix:@"_"]) {
            ivarName = [ivarName substringFromIndex:1];
        }
        if (ivarName.length && ![names containsObject:ivarName]) {
            [names addObject:ivarName];
        }
    }];
    return names.copy;
}

- (NSArray *)_compactHierarchyPathFromContexts:(NSArray<NSDictionary *> *)path {
    NSMutableArray *compactPath = [NSMutableArray array];
    [path enumerateObjectsUsingBlock:^(NSDictionary *node, NSUInteger idx, BOOL *stop) {
        NSString *name = [self _codexDisplayNameForHierarchyNode:node];
        NSDictionary *displayingObject = node[@"displayingObject"];
        [compactPath addObject:@{
            @"name": name ?: @"",
            @"class": [self _codexClassNameFromObjectContext:displayingObject],
            @"frameToRoot": node[@"frameToRoot"] ?: @{}
        }];
    }];
    return compactPath.copy;
}

- (NSArray *)_compactConstraintContexts:(NSArray<NSDictionary *> *)constraints {
    NSMutableArray *compactConstraints = [NSMutableArray array];
    [constraints enumerateObjectsUsingBlock:^(NSDictionary *constraint, NSUInteger idx, BOOL *stop) {
        [compactConstraints addObject:@{
            @"identifier": constraint[@"identifier"] ?: @"",
            @"active": constraint[@"active"] ?: @NO,
            @"effective": constraint[@"effective"] ?: @NO,
            @"first": [self _compactConstraintItem:constraint[@"firstItem"] attribute:constraint[@"firstAttribute"]],
            @"relation": constraint[@"relation"] ?: @"",
            @"second": [self _compactConstraintItem:constraint[@"secondItem"] attribute:constraint[@"secondAttribute"]],
            @"multiplier": constraint[@"multiplier"] ?: @1,
            @"constant": constraint[@"constant"] ?: @0,
            @"priority": constraint[@"priority"] ?: @0
        }];
    }];
    return compactConstraints.copy;
}

- (NSDictionary *)_compactConstraintItem:(NSDictionary *)item attribute:(NSString *)attribute {
    return @{
        @"class": [self _codexClassNameFromObjectContext:item],
        @"attribute": attribute ?: @""
    };
}

- (NSString *)_codexClipboardPromptWithProjectPath:(NSString *)projectPath {
    NSDictionary *context = [self _compactCodexBatchContextWithProjectPath:projectPath];
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:context options:NSJSONWritingPrettyPrinted error:nil];
    NSString *json = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding] ?: @"{}";
    return [NSString stringWithFormat:
            @"请在 iOS 项目 `%@` 中按 LookIn 可视化编辑请求修改源码。\n"
            "优先用 target 的 variable/ivars、viewController、hierarchyPath、frameToRoot 和 constraints 定位；若定位不唯一，做保守修改并说明不确定性。最终用中文简述改动和验证。\n\n"
            "LookIn compact context:\n```json\n%@\n```",
            projectPath ?: @"", json];
}

- (void)_runCodexWithContext:(NSDictionary *)context projectPath:(NSString *)projectPath clearPendingWhenDone:(BOOL)clearPendingWhenDone {
    NSError *error = nil;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:context options:NSJSONWritingPrettyPrinted error:&error];
    if (!jsonData || error) {
        AlertErrorText(NSLocalizedString(@"Failed to build Codex context.", nil), error.localizedDescription ?: @"", self.view.window);
        return;
    }
    
    NSString *sessionID = [NSUUID UUID].UUIDString;
    NSString *contextPath = [NSTemporaryDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"lookin-codex-context-%@.json", sessionID]];
    NSString *lastMessagePath = [NSTemporaryDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"lookin-codex-result-%@.txt", sessionID]];
    if (![jsonData writeToFile:contextPath options:NSDataWritingAtomic error:&error]) {
        AlertErrorText(NSLocalizedString(@"Failed to write Codex context.", nil), error.localizedDescription ?: @"", self.view.window);
        return;
    }
    
    NSString *prompt = [NSString stringWithFormat:
                        @"按 LookIn compact context 修改本地 iOS 项目源码：%@\n"
                        "用 edits[].targets 的 variable/ivars、viewController、hierarchyPath、frameToRoot、constraints 定位 UI。"
                        "合并重复改动；定位不唯一时保守修改并说明依据。完成后尽量运行轻量检查，最终用中文简述改动文件和验证结果。",
                        contextPath];
    
    NSString *codexPath = [self _codexExecutablePath];
    if (!codexPath.length) {
        AlertErrorText(NSLocalizedString(@"Cannot find Codex CLI.", nil), NSLocalizedString(@"Please install Codex CLI or ChatGPT.app, then try again.", nil), self.view.window);
        return;
    }
    
    NSString *command = [NSString stringWithFormat:@"%@ exec --json --sandbox workspace-write --skip-git-repo-check -C %@ -o %@ %@",
                         [self _shellQuotedString:codexPath],
                         [self _shellQuotedString:projectPath],
                         [self _shellQuotedString:lastMessagePath],
                         [self _shellQuotedString:prompt]];
    
    NSPipe *pipe = [NSPipe pipe];
    NSTask *task = [NSTask new];
    task.launchPath = @"/bin/zsh";
    task.arguments = @[@"-lc", [NSString stringWithFormat:@"exec %@", command]];
    task.standardOutput = pipe;
    task.standardError = pipe;
    
    [self _showCodexEditorForItems:[self _codexTargetItemsForCurrentItem:self.dataSource.selectedItem] focusInput:NO];
    self.codexEditorDidRequestStop = NO;
    [self _setCodexEditorRunning:YES statusText:NSLocalizedString(@"执行中，Codex 正在分析并修改源码...", nil)];
    [self _appendCodexProgressText:[NSString stringWithFormat:NSLocalizedString(@"\nCodex started\nProject: %@\nContext: %@\n", nil), projectPath ?: @"", contextPath] toTextView:self.codexEditorTextView];
    NSTextView *progressView = self.codexEditorTextView;
    NSMutableData *allOutputData = [NSMutableData data];
    __block NSMutableString *jsonLineBuffer = [NSMutableString string];
    @weakify(self);
    pipe.fileHandleForReading.readabilityHandler = ^(NSFileHandle *handle) {
        NSData *data = handle.availableData;
        if (!data.length) {
            return;
        }
        [allOutputData appendData:data];
        NSString *text = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding] ?: @"";
        dispatch_async(dispatch_get_main_queue(), ^{
            @strongify(self);
            [self _appendFilteredCodexCLIOutput:text lineBuffer:jsonLineBuffer toTextView:progressView];
        });
    };
    task.terminationHandler = ^(NSTask *finishedTask) {
        pipe.fileHandleForReading.readabilityHandler = nil;
        NSString *output = [[NSString alloc] initWithData:allOutputData encoding:NSUTF8StringEncoding] ?: @"";
        NSString *lastMessage = [NSString stringWithContentsOfFile:lastMessagePath encoding:NSUTF8StringEncoding error:nil];
        dispatch_async(dispatch_get_main_queue(), ^{
            @strongify(self);
            BOOL didStop = self.codexEditorDidRequestStop;
            self.codexRunningTask = nil;
            if (didStop) {
                self.codexEditorDidRequestStop = NO;
                [self _appendCodexStoppedTextToTextView:self.codexEditorTextView];
                [self _setCodexEditorRunning:NO statusText:NSLocalizedString(@"已停止，可修改指令后重新执行", nil)];
                return;
            }
            if (clearPendingWhenDone && finishedTask.terminationStatus == 0) {
                [self.pendingCodexEdits removeAllObjects];
                [self _clearCodexBadges];
            }
            NSString *summary = lastMessage.length ? lastMessage : output;
            [self _appendCodexResultText:summary ?: @"" status:finishedTask.terminationStatus contextPath:contextPath toTextView:self.codexEditorTextView];
            [self _setCodexEditorRunning:NO statusText:finishedTask.terminationStatus == 0 ? NSLocalizedString(@"执行完成", nil) : NSLocalizedString(@"执行失败", nil)];
        });
    };
    
    @try {
        [task launch];
        self.codexRunningTask = task;
    } @catch (NSException *exception) {
        self.codexRunningTask = nil;
        [self _setCodexEditorRunning:NO statusText:NSLocalizedString(@"启动失败", nil)];
        AlertErrorText(NSLocalizedString(@"Failed to start Codex.", nil), exception.reason ?: @"", self.view.window);
    }
}

- (void)_runCodexWithItem:(LookinDisplayItem *)item request:(NSString *)request projectPath:(NSString *)projectPath {
    NSError *error = nil;
    NSDictionary *context = [self _codexContextForItem:item projectPath:projectPath userRequest:request];
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:context options:NSJSONWritingPrettyPrinted error:&error];
    if (!jsonData || error) {
        AlertErrorText(NSLocalizedString(@"Failed to build Codex context.", nil), error.localizedDescription ?: @"", self.view.window);
        return;
    }
    
    NSString *sessionID = [NSUUID UUID].UUIDString;
    NSString *contextPath = [NSTemporaryDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"lookin-codex-context-%@.json", sessionID]];
    NSString *lastMessagePath = [NSTemporaryDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"lookin-codex-result-%@.txt", sessionID]];
    if (![jsonData writeToFile:contextPath options:NSDataWritingAtomic error:&error]) {
        AlertErrorText(NSLocalizedString(@"Failed to write Codex context.", nil), error.localizedDescription ?: @"", self.view.window);
        return;
    }
    
    NSString *prompt = [NSString stringWithFormat:
                        @"你是一个 iOS UI 修改助手。用户在 LookIn Mac 预览中选中了一个运行时控件，并希望你直接修改本地 iOS 项目源码。\n"
                        "请先读取上下文 JSON：%@\n"
                        "用户需求：%@\n\n"
                        "执行要求：\n"
                        "1. 使用上下文中的 class、ivarTraces、hostViewController、constraints、hierarchyPath 等信息定位源码。\n"
                        "2. 优先修改源码中的布局/样式定义，不要改 LookIn 生成的临时文件。\n"
                        "3. 如果定位不唯一，请做最保守的修改，并在最终说明里写出依据和不确定性。\n"
                        "4. 修改后尽量运行与项目匹配的轻量检查；如果无法运行，请说明原因。\n"
                        "5. 最终回答用中文，简洁列出修改了哪些文件以及是否需要重新运行 App/刷新 LookIn。",
                        contextPath, request];
    
    NSString *codexPath = [self _codexExecutablePath];
    if (!codexPath.length) {
        AlertErrorText(NSLocalizedString(@"Cannot find Codex CLI.", nil), NSLocalizedString(@"Please install Codex CLI or ChatGPT.app, then try again.", nil), self.view.window);
        return;
    }
    
    NSString *command = [NSString stringWithFormat:@"%@ exec --sandbox workspace-write --skip-git-repo-check -C %@ -o %@ %@",
                         [self _shellQuotedString:codexPath],
                         [self _shellQuotedString:projectPath],
                         [self _shellQuotedString:lastMessagePath],
                         [self _shellQuotedString:prompt]];
    
    NSPipe *pipe = [NSPipe pipe];
    NSTask *task = [NSTask new];
    task.launchPath = @"/bin/zsh";
    task.arguments = @[@"-lc", [NSString stringWithFormat:@"exec %@", command]];
    task.standardOutput = pipe;
    task.standardError = pipe;
    
    [self _showCodexEditorForItems:@[item] focusInput:NO];
    self.codexEditorDidRequestStop = NO;
    [self _setCodexEditorRunning:YES statusText:NSLocalizedString(@"执行中，Codex 正在分析并修改源码...", nil)];
    [self _appendCodexProgressText:[NSString stringWithFormat:NSLocalizedString(@"\nCodex started\nProject: %@\nContext: %@\n", nil), projectPath ?: @"", contextPath] toTextView:self.codexEditorTextView];
    
    @weakify(self);
    task.terminationHandler = ^(NSTask *finishedTask) {
        NSData *outputData = [[pipe fileHandleForReading] readDataToEndOfFile];
        NSString *output = [[NSString alloc] initWithData:outputData encoding:NSUTF8StringEncoding] ?: @"";
        NSString *lastMessage = [NSString stringWithContentsOfFile:lastMessagePath encoding:NSUTF8StringEncoding error:nil];
        dispatch_async(dispatch_get_main_queue(), ^{
            @strongify(self);
            BOOL didStop = self.codexEditorDidRequestStop;
            self.codexRunningTask = nil;
            if (didStop) {
                self.codexEditorDidRequestStop = NO;
                [self _appendCodexStoppedTextToTextView:self.codexEditorTextView];
                [self _setCodexEditorRunning:NO statusText:NSLocalizedString(@"已停止，可修改指令后重新执行", nil)];
                return;
            }
            NSString *summary = lastMessage.length ? lastMessage : output;
            [self _appendCodexResultText:summary ?: @"" status:finishedTask.terminationStatus contextPath:contextPath toTextView:self.codexEditorTextView];
            [self _setCodexEditorRunning:NO statusText:finishedTask.terminationStatus == 0 ? NSLocalizedString(@"执行完成", nil) : NSLocalizedString(@"执行失败", nil)];
        });
    };
    
    @try {
        [task launch];
        self.codexRunningTask = task;
    } @catch (NSException *exception) {
        self.codexRunningTask = nil;
        [self _setCodexEditorRunning:NO statusText:NSLocalizedString(@"启动失败", nil)];
        AlertErrorText(NSLocalizedString(@"Failed to start Codex.", nil), exception.reason ?: @"", self.view.window);
    }
}

- (NSDictionary *)_codexContextForItem:(LookinDisplayItem *)item projectPath:(NSString *)projectPath userRequest:(NSString *)request {
    LookinAppInfo *appInfo = self.dataSource.rawHierarchyInfo.appInfo;
    NSMutableDictionary *dict = [NSMutableDictionary dictionary];
    dict[@"schema"] = @"lookin.codex-edit-context.v1";
    dict[@"userRequest"] = request ?: @"";
    dict[@"projectPath"] = projectPath ?: @"";
    dict[@"app"] = @{
        @"name": appInfo.appName ?: @"",
        @"bundleIdentifier": appInfo.appBundleIdentifier ?: @"",
        @"device": appInfo.deviceDescription ?: @"",
        @"os": appInfo.osDescription ?: @"",
        @"screen": [self _dictionaryFromRect:CGRectMake(0, 0, appInfo.screenWidth, appInfo.screenHeight)]
    };
    dict[@"selectedItem"] = [self _codexSelectedItemContextForItem:item];
    return dict;
}

- (NSDictionary *)_codexSelectedItemContextForItem:(LookinDisplayItem *)item {
    LookinObject *displayingObject = item.displayingObject;
    return @{
        @"mentionTitle": [self _codexMentionTitleForItem:item] ?: @"",
        @"title": item.title ?: @"",
        @"subtitle": item.subtitle ?: @"",
        @"frame": [self _dictionaryFromRect:item.frame],
        @"bounds": [self _dictionaryFromRect:item.bounds],
        @"frameToRoot": [self _dictionaryFromRect:[item calculateFrameToRoot]],
        @"viewObject": [self _dictionaryFromObject:item.viewObject],
        @"layerObject": [self _dictionaryFromObject:item.layerObject],
        @"hostViewControllerObject": [self _dictionaryFromObject:item.hostViewControllerObject],
        @"displayingObject": [self _dictionaryFromObject:displayingObject],
        @"ivarTraces": [self _arrayFromIvarTraces:displayingObject.ivarTraces],
        @"constraints": [self _constraintsFromItem:item],
        @"hierarchyPath": [self _hierarchyPathFromItem:item]
    };
}

- (NSDictionary *)_dictionaryFromObject:(LookinObject *)object {
    if (!object) {
        return @{};
    }
    return @{
        @"oid": @(object.oid),
        @"memoryAddress": object.memoryAddress ?: @"",
        @"rawClassName": object.rawClassName ?: @"",
        @"simpleClassName": object.lk_simpleDemangledClassName ?: @"",
        @"completedClassName": object.lk_completedDemangledClassName ?: @"",
        @"specialTrace": object.specialTrace ?: @"",
        @"classChainList": object.classChainList ?: @[]
    };
}

- (NSArray *)_arrayFromIvarTraces:(NSArray<LookinIvarTrace *> *)traces {
    return [traces lookin_map:^id(NSUInteger idx, LookinIvarTrace *trace) {
        return @{
            @"relation": trace.relation ?: @"",
            @"hostClassName": trace.hostClassName ?: @"",
            @"ivarName": trace.ivarName ?: @""
        };
    }] ?: @[];
}

- (NSArray *)_constraintsFromItem:(LookinDisplayItem *)item {
    NSMutableArray *constraints = [NSMutableArray array];
    [[item queryAllAttrGroupList] enumerateObjectsUsingBlock:^(LookinAttributesGroup *group, NSUInteger groupIdx, BOOL *stopGroup) {
        [group.attrSections enumerateObjectsUsingBlock:^(LookinAttributesSection *section, NSUInteger sectionIdx, BOOL *stopSection) {
            [section.attributes enumerateObjectsUsingBlock:^(LookinAttribute *attribute, NSUInteger attrIdx, BOOL *stopAttr) {
                if (![attribute.identifier isEqualToString:LookinAttr_AutoLayout_Constraints_Constraints]) {
                    return;
                }
                if (![attribute.value isKindOfClass:[NSArray class]]) {
                    return;
                }
                [(NSArray *)attribute.value enumerateObjectsUsingBlock:^(LookinAutoLayoutConstraint *constraint, NSUInteger idx, BOOL *stopConstraint) {
                    if (![constraint isKindOfClass:[LookinAutoLayoutConstraint class]]) {
                        return;
                    }
                    [constraints addObject:[self _dictionaryFromConstraint:constraint]];
                }];
            }];
        }];
    }];
    return constraints.copy;
}

- (NSDictionary *)_dictionaryFromConstraint:(LookinAutoLayoutConstraint *)constraint {
    return @{
        @"effective": @(constraint.effective),
        @"active": @(constraint.active),
        @"identifier": constraint.identifier ?: @"",
        @"firstItem": [self _dictionaryFromObject:constraint.firstItem],
        @"firstItemType": @((NSInteger)constraint.firstItemType),
        @"firstAttribute": [LookinAutoLayoutConstraint descriptionWithAttributeInt:constraint.firstAttribute] ?: @"",
        @"relation": [LookinAutoLayoutConstraint symbolWithRelation:constraint.relation] ?: @"",
        @"secondItem": [self _dictionaryFromObject:constraint.secondItem],
        @"secondItemType": @((NSInteger)constraint.secondItemType),
        @"secondAttribute": [LookinAutoLayoutConstraint descriptionWithAttributeInt:constraint.secondAttribute] ?: @"",
        @"multiplier": @(constraint.multiplier),
        @"constant": @(constraint.constant),
        @"priority": @(constraint.priority)
    };
}

- (NSArray *)_hierarchyPathFromItem:(LookinDisplayItem *)item {
    NSMutableArray *path = [NSMutableArray array];
    [item enumerateSelfAndAncestors:^(LookinDisplayItem *ancestor, BOOL *stop) {
        [path addObject:@{
            @"mentionTitle": [self _codexMentionTitleForItem:ancestor] ?: @"",
            @"title": ancestor.title ?: @"",
            @"subtitle": ancestor.subtitle ?: @"",
            @"frameToRoot": [self _dictionaryFromRect:[ancestor calculateFrameToRoot]],
            @"displayingObject": [self _dictionaryFromObject:ancestor.displayingObject],
            @"ivarTraces": [self _arrayFromIvarTraces:ancestor.displayingObject.ivarTraces]
        }];
    }];
    return [[[path reverseObjectEnumerator] allObjects] copy];
}

- (NSDictionary *)_dictionaryFromRect:(CGRect)rect {
    return @{
        @"x": @(rect.origin.x),
        @"y": @(rect.origin.y),
        @"width": @(rect.size.width),
        @"height": @(rect.size.height)
    };
}

- (NSString *)_codexProjectPathDefaultsKey {
    NSString *bundleID = self.dataSource.rawHierarchyInfo.appInfo.appBundleIdentifier;
    if (!bundleID.length) {
        bundleID = @"default";
    }
    return [LKCodexProjectPathDefaultsPrefix stringByAppendingString:bundleID];
}

- (NSString *)_shellQuotedString:(NSString *)string {
    NSString *escaped = [string stringByReplacingOccurrencesOfString:@"'" withString:@"'\\''"];
    return [NSString stringWithFormat:@"'%@'", escaped];
}

- (NSString *)_codexExecutablePath {
    NSArray<NSString *> *candidatePaths = @[
        @"/Applications/ChatGPT.app/Contents/Resources/codex",
        @"/opt/homebrew/bin/codex",
        @"/usr/local/bin/codex",
        @"/usr/bin/codex"
    ];
    NSFileManager *fileManager = [NSFileManager defaultManager];
    for (NSString *path in candidatePaths) {
        if ([fileManager isExecutableFileAtPath:path]) {
            return path;
        }
    }
    
    NSPipe *pipe = [NSPipe pipe];
    NSTask *task = [NSTask new];
    task.launchPath = @"/bin/zsh";
    task.arguments = @[@"-lc", @"command -v codex"];
    task.standardOutput = pipe;
    task.standardError = [NSPipe pipe];
    @try {
        [task launch];
        [task waitUntilExit];
    } @catch (NSException *exception) {
        return nil;
    }
    NSData *data = [[pipe fileHandleForReading] readDataToEndOfFile];
    NSString *path = [[[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (path.length && [fileManager isExecutableFileAtPath:path]) {
        return path;
    }
    return nil;
}

- (NSArray<LookinDisplayItem *> *)_codexTargetItemsForCurrentItem:(LookinDisplayItem *)currentItem {
    if (self.codexSelectedItems.count) {
        return self.codexSelectedItems.copy;
    }
    return currentItem ? @[currentItem] : @[];
}

- (BOOL)_codexSelectionContainsItem:(LookinDisplayItem *)item {
    return [self _indexOfCodexSelectedItem:item] != NSNotFound;
}

- (NSUInteger)_indexOfCodexSelectedItem:(LookinDisplayItem *)item {
    if (!item) {
        return NSNotFound;
    }
    unsigned long oid = item.displayingObject.oid;
    return [self.codexSelectedItems indexOfObjectPassingTest:^BOOL(LookinDisplayItem *selectedItem, NSUInteger idx, BOOL *stop) {
        return selectedItem.displayingObject.oid == oid;
    }];
}

- (NSUInteger)_indexOfCodexMentionedItem:(LookinDisplayItem *)item {
    if (!item) {
        return NSNotFound;
    }
    unsigned long oid = item.displayingObject.oid;
    return [self.codexEditorMentionedItems indexOfObjectPassingTest:^BOOL(LookinDisplayItem *selectedItem, NSUInteger idx, BOOL *stop) {
        return selectedItem.displayingObject.oid == oid;
    }];
}

- (NSPoint)_codexBadgePointForItem:(LookinDisplayItem *)item {
    if (item.previewNode) {
        SCNVector3 projectedPoint = [self.previewView projectPoint:item.previewNode.position];
        if (isfinite(projectedPoint.x) && isfinite(projectedPoint.y)) {
            return NSMakePoint(projectedPoint.x, projectedPoint.y);
        }
    }
    return NSMakePoint(NSMidX(self.previewView.bounds), NSMidY(self.previewView.bounds));
}

- (void)_scheduleCodexMentionBadgeLayout {
    [self _layoutCodexMentionBadges];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.35 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self _layoutCodexMentionBadges];
    });
}

- (void)_layoutCodexMentionBadges {
    NSUInteger count = MIN(self.codexEditorMentionedItems.count, self.codexMentionBadgeViews.count);
    if (!count) {
        return;
    }
    for (NSUInteger idx = 0; idx < count; idx++) {
        LookinDisplayItem *item = self.codexEditorMentionedItems[idx];
        NSView *badge = self.codexMentionBadgeViews[idx];
        [self _positionCodexBadge:badge nearPoint:[self _codexBadgePointForItem:item] stackIndex:idx];
    }
}

- (void)_removeCodexMentionBadgesAtIndexes:(NSIndexSet *)indexes {
    if (!indexes.count) {
        return;
    }
    
    NSMutableArray<NSView *> *removedViews = [NSMutableArray array];
    NSMutableIndexSet *validIndexes = [NSMutableIndexSet indexSet];
    [indexes enumerateIndexesUsingBlock:^(NSUInteger idx, BOOL *stop) {
        if (idx < self.codexMentionBadgeViews.count) {
            [removedViews addObject:self.codexMentionBadgeViews[idx]];
            [validIndexes addIndex:idx];
        }
    }];
    [removedViews enumerateObjectsUsingBlock:^(NSView *view, NSUInteger idx, BOOL *stop) {
        [view removeFromSuperview];
        [self.codexBadgeViews removeObject:view];
    }];
    [self.codexMentionBadgeViews removeObjectsAtIndexes:validIndexes];
}

- (NSString *)_codexMentionTitleForItem:(LookinDisplayItem *)item {
    __block NSString *title = nil;
    [item.displayingObject.ivarTraces enumerateObjectsUsingBlock:^(LookinIvarTrace *trace, NSUInteger idx, BOOL *stop) {
        NSString *ivarName = trace.ivarName;
        if (!ivarName.length) {
            return;
        }
        if ([ivarName hasPrefix:@"_"]) {
            ivarName = [ivarName substringFromIndex:1];
        }
        if (ivarName.length) {
            title = ivarName;
            *stop = YES;
        }
    }];
    if (!title.length) {
        title = item.title.length ? item.title : item.displayingObject.lk_simpleDemangledClassName;
    }
    if (!title.length) {
        title = item.subtitle.length ? item.subtitle : @"Control";
    }
    title = [title stringByReplacingOccurrencesOfString:@" " withString:@"_"];
    return title.length > 36 ? [[title substringToIndex:36] stringByAppendingString:@"..."] : title;
}

- (NSString *)_codexLocationDescriptionForTargetContext:(NSDictionary *)target {
    NSString *targetName = target[@"mentionTitle"] ?: target[@"title"] ?: @"control";
    NSArray<NSDictionary *> *hierarchyPath = target[@"hierarchyPath"];
    NSMutableArray<NSString *> *pathComponents = [NSMutableArray array];
    
    [hierarchyPath enumerateObjectsUsingBlock:^(NSDictionary *node, NSUInteger idx, BOOL *stop) {
        NSString *name = [self _codexDisplayNameForHierarchyNode:node];
        if (!name.length) {
            return;
        }
        if (pathComponents.count && [pathComponents.lastObject isEqualToString:name]) {
            return;
        }
        [pathComponents addObject:name];
    }];
    
    if (pathComponents.count && [[pathComponents lastObject] isEqualToString:targetName]) {
        [pathComponents removeLastObject];
    }
    
    NSDictionary *frameToRoot = target[@"frameToRoot"] ?: target[@"frame"];
    NSString *frameText = @"";
    if ([frameToRoot isKindOfClass:[NSDictionary class]]) {
        frameText = [NSString stringWithFormat:@" frameToRoot(x:%@ y:%@ w:%@ h:%@)",
                     frameToRoot[@"x"] ?: @"?",
                     frameToRoot[@"y"] ?: @"?",
                     frameToRoot[@"width"] ?: @"?",
                     frameToRoot[@"height"] ?: @"?"];
    }
    
    if (!pathComponents.count) {
        return [NSString stringWithFormat:@"%@%@", targetName, frameText];
    }
    
    NSString *pageName = [self _codexPageNameFromPathComponents:pathComponents];
    NSString *pathText = [pathComponents componentsJoinedByString:@" > "];
    if (pageName.length) {
        return [NSString stringWithFormat:@"%@ 位于 %@ 页面链路中：%@ > %@%@", targetName, pageName, pathText, targetName, frameText];
    }
    return [NSString stringWithFormat:@"%@ 位于 %@ > %@%@", targetName, pathText, targetName, frameText];
}

- (NSString *)_codexDisplayNameForHierarchyNode:(NSDictionary *)node {
    NSString *mentionTitle = node[@"mentionTitle"];
    if (mentionTitle.length && ![mentionTitle isEqualToString:@"Control"]) {
        return mentionTitle;
    }
    
    NSArray<NSDictionary *> *ivarTraces = node[@"ivarTraces"];
    for (NSDictionary *trace in ivarTraces) {
        NSString *ivarName = trace[@"ivarName"];
        if (!ivarName.length) {
            continue;
        }
        if ([ivarName hasPrefix:@"_"]) {
            ivarName = [ivarName substringFromIndex:1];
        }
        if (ivarName.length) {
            return ivarName;
        }
    }
    
    NSDictionary *displayingObject = node[@"displayingObject"];
    NSString *className = displayingObject[@"completedClassName"] ?: displayingObject[@"simpleClassName"] ?: displayingObject[@"rawClassName"];
    if (className.length) {
        return className;
    }
    
    NSString *title = node[@"title"];
    if (title.length) {
        return title;
    }
    return node[@"subtitle"] ?: @"";
}

- (NSString *)_codexPageNameFromPathComponents:(NSArray<NSString *> *)components {
    __block NSString *pageName = nil;
    [components enumerateObjectsUsingBlock:^(NSString *component, NSUInteger idx, BOOL *stop) {
        if ([component containsString:@"ViewController"] || [component containsString:@"Controller"]) {
            pageName = component;
        }
    }];
    return pageName;
}

- (NSView *)_addCodexBadgeWithText:(NSString *)text atPoint:(NSPoint)point {
    NSString *badgeText = text.length > 80 ? [[text substringToIndex:80] stringByAppendingString:@"..."] : text;
    NSTextField *label = [NSTextField labelWithString:badgeText ?: @""];
    label.font = [NSFont systemFontOfSize:11 weight:NSFontWeightMedium];
    label.textColor = NSColor.whiteColor;
    label.lineBreakMode = NSLineBreakByTruncatingTail;
    label.wantsLayer = YES;
    label.layer.backgroundColor = [NSColor colorWithCalibratedRed:.12 green:.18 blue:.24 alpha:.92].CGColor;
    label.layer.cornerRadius = 5;
    label.layer.borderColor = [NSColor colorWithCalibratedRed:.37 green:.72 blue:1 alpha:1].CGColor;
    label.layer.borderWidth = 1;
    [label sizeToFit];
    CGFloat width = MIN(MAX(label.frame.size.width + 16, 80), 320);
    CGFloat height = 24;
    CGFloat x = MIN(MAX(point.x + 10, 6), MAX(6, self.previewView.bounds.size.width - width - 6));
    CGFloat y = MIN(MAX(point.y + 10 + self.codexBadgeViews.count * (height + 4), 6), MAX(6, self.previewView.bounds.size.height - height - 6));
    label.frame = NSMakeRect(x, y, width, height);
    [self.previewView addSubview:label];
    [self.codexBadgeViews addObject:label];
    return label;
}

- (void)_positionCodexBadge:(NSView *)badge nearPoint:(NSPoint)point stackIndex:(NSUInteger)stackIndex {
    if (!badge) {
        return;
    }
    CGFloat width = badge.frame.size.width;
    CGFloat height = badge.frame.size.height;
    CGFloat x = MIN(MAX(point.x + 10, 6), MAX(6, self.previewView.bounds.size.width - width - 6));
    CGFloat y = MIN(MAX(point.y + 10 + stackIndex * (height + 4), 6), MAX(6, self.previewView.bounds.size.height - height - 6));
    badge.frame = NSMakeRect(x, y, width, height);
}

- (void)_clearCodexBadges {
    [self.codexBadgeViews enumerateObjectsUsingBlock:^(NSView *view, NSUInteger idx, BOOL *stop) {
        [view removeFromSuperview];
    }];
    [self.codexBadgeViews removeAllObjects];
    [self.codexMentionBadgeViews removeAllObjects];
}

- (NSString *)_pendingCodexEditsSummary {
    if (!self.pendingCodexEdits.count) {
        return NSLocalizedString(@"No pending edits.", nil);
    }
    NSMutableArray<NSString *> *lines = [NSMutableArray array];
    [self.pendingCodexEdits enumerateObjectsUsingBlock:^(NSDictionary *edit, NSUInteger idx, BOOL *stop) {
        NSArray *targets = edit[@"targets"];
        NSString *request = edit[@"request"] ?: @"";
        [lines addObject:[NSString stringWithFormat:@"%@. %@ (%@ target(s))", @(idx + 1), request, @(targets.count)]];
    }];
    return [lines componentsJoinedByString:@"\n"];
}

- (NSTextView *)_showCodexProgressWindowWithContextPath:(NSString *)contextPath {
    NSRect frame = NSMakeRect(0, 0, 760, 420);
    NSWindow *window = [[NSWindow alloc] initWithContentRect:frame styleMask:NSWindowStyleMaskTitled|NSWindowStyleMaskClosable|NSWindowStyleMaskResizable backing:NSBackingStoreBuffered defer:NO];
    window.title = NSLocalizedString(@"Codex Progress", nil);
    window.releasedWhenClosed = NO;
    [window center];
    
    NSScrollView *scrollView = [[NSScrollView alloc] initWithFrame:frame];
    scrollView.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    scrollView.hasVerticalScroller = YES;
    NSTextView *textView = [[NSTextView alloc] initWithFrame:frame];
    textView.editable = NO;
    textView.font = [NSFont monospacedSystemFontOfSize:12 weight:NSFontWeightRegular];
    textView.drawsBackground = YES;
    textView.backgroundColor = [NSColor colorWithCalibratedWhite:.08 alpha:1];
    textView.textColor = [NSColor colorWithCalibratedWhite:.9 alpha:1];
    textView.string = [NSString stringWithFormat:@"Context: %@\n\n", contextPath];
    scrollView.documentView = textView;
    window.contentView = scrollView;
    self.codexProgressWindow = window;
    [window makeKeyAndOrderFront:nil];
    return textView;
}

- (void)_appendCodexProgressText:(NSString *)text toTextView:(NSTextView *)textView {
    [self _appendCodexProgressText:text color:[NSColor colorWithCalibratedWhite:.9 alpha:1] toTextView:textView];
}

- (void)_appendCodexProgressText:(NSString *)text color:(NSColor *)color toTextView:(NSTextView *)textView {
    if (!text.length || !textView) {
        return;
    }
    NSDictionary *attrs = @{
        NSForegroundColorAttributeName: color ?: [NSColor colorWithCalibratedWhite:.9 alpha:1],
        NSFontAttributeName: [NSFont monospacedSystemFontOfSize:12 weight:NSFontWeightRegular]
    };
    NSAttributedString *attrString = [[NSAttributedString alloc] initWithString:text attributes:attrs];
    [[textView textStorage] appendAttributedString:attrString];
    [textView scrollRangeToVisible:NSMakeRange(textView.string.length, 0)];
}

- (void)_setCodexEditorRunning:(BOOL)running statusText:(NSString *)statusText {
    self.codexEditorIsRunning = running;
    self.codexEditorExecuteButton.enabled = !running;
    self.codexEditorStopButton.enabled = running;
    self.codexEditorExecuteButton.title = running ? NSLocalizedString(@"执行中...", nil) : NSLocalizedString(@"立即执行", nil);
    self.codexEditorStatusLabel.stringValue = statusText ?: @"";
    self.codexEditorStatusLabel.textColor = running ? [NSColor colorWithCalibratedRed:.36 green:.72 blue:1 alpha:1] : [NSColor colorWithCalibratedWhite:.72 alpha:1];
    self.codexEditorProgressIndicator.hidden = !running;
    if (running) {
        [self.codexEditorProgressIndicator startAnimation:nil];
    } else {
        [self.codexEditorProgressIndicator stopAnimation:nil];
    }
}

- (void)_appendCodexStoppedTextToTextView:(NSTextView *)textView {
    [self _appendCodexProgressText:NSLocalizedString(@"\n已停止 Codex 任务。待执行的编辑内容已保留，修改指令后可重新执行。\n", nil)
                             color:[NSColor colorWithCalibratedWhite:.72 alpha:1]
                        toTextView:textView];
}

- (void)_appendFilteredCodexCLIOutput:(NSString *)text lineBuffer:(NSMutableString *)lineBuffer toTextView:(NSTextView *)textView {
    if (!text.length || !lineBuffer || !textView) {
        return;
    }
    
    [lineBuffer appendString:text];
    NSArray<NSString *> *lines = [lineBuffer componentsSeparatedByCharactersInSet:[NSCharacterSet newlineCharacterSet]];
    if (!lines.count) {
        return;
    }
    
    NSString *lastLine = lines.lastObject ?: @"";
    [lineBuffer setString:lastLine];
    
    for (NSUInteger idx = 0; idx + 1 < lines.count; idx++) {
        NSString *line = [lines[idx] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (!line.length || ![line hasPrefix:@"{"]) {
            continue;
        }
        
        NSData *data = [line dataUsingEncoding:NSUTF8StringEncoding];
        NSDictionary *event = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
        if (![event isKindOfClass:[NSDictionary class]]) {
            continue;
        }
        
        NSColor *color = nil;
        NSString *displayText = [self _codexProgressDisplayTextFromEvent:event color:&color];
        if (displayText.length) {
            [self _appendCodexProgressText:displayText color:color toTextView:textView];
        }
    }
}

- (NSString *)_codexProgressDisplayTextFromEvent:(NSDictionary *)event color:(NSColor **)color {
    NSString *type = event[@"type"];
    NSDictionary *item = [event[@"item"] isKindOfClass:[NSDictionary class]] ? event[@"item"] : nil;
    NSString *itemType = item[@"type"];
    
    if ([type isEqualToString:@"turn.started"]) {
        return NSLocalizedString(@"Analyzing request...\n", nil);
    }
    
    if ([type isEqualToString:@"item.started"] && [itemType isEqualToString:@"command_execution"]) {
        NSString *command = [self _codexShortDisplayString:item[@"command"] maxLength:180];
        if (command.length) {
            return [NSString stringWithFormat:NSLocalizedString(@"Run: %@\n", nil), command];
        }
    }
    
    if ([type isEqualToString:@"item.completed"] && [itemType isEqualToString:@"command_execution"]) {
        NSString *command = [self _codexShortDisplayString:item[@"command"] maxLength:140];
        NSNumber *exitCode = item[@"exit_code"];
        NSString *status = [exitCode integerValue] == 0 ? NSLocalizedString(@"done", nil) : NSLocalizedString(@"failed", nil);
        if ([exitCode integerValue] != 0 && color) {
            *color = [NSColor colorWithCalibratedRed:1 green:.32 blue:.32 alpha:1];
        }
        NSMutableString *line = [NSMutableString stringWithFormat:NSLocalizedString(@"%@ · %@\n", nil), status, command ?: @""];
        NSString *output = [self _codexShortDisplayString:item[@"aggregated_output"] maxLength:500];
        if ([exitCode integerValue] != 0 && output.length) {
            [line appendFormat:@"%@\n", output];
        }
        return line;
    }
    
    if ([type isEqualToString:@"item.completed"] && [itemType isEqualToString:@"error"]) {
        NSString *message = item[@"message"];
        if ([message containsString:@"Skill descriptions were shortened"]) {
            return nil;
        }
        if (color) {
            *color = [NSColor colorWithCalibratedRed:1 green:.32 blue:.32 alpha:1];
        }
        return [NSString stringWithFormat:NSLocalizedString(@"Warning: %@\n", nil), [self _codexShortDisplayString:message maxLength:300]];
    }
    
    if ([type isEqualToString:@"turn.completed"]) {
        NSDictionary *usage = [event[@"usage"] isKindOfClass:[NSDictionary class]] ? event[@"usage"] : nil;
        NSNumber *outputTokens = usage[@"output_tokens"];
        if (outputTokens) {
            return [NSString stringWithFormat:NSLocalizedString(@"Completed reasoning · output tokens %@\n", nil), outputTokens];
        }
        return NSLocalizedString(@"Completed reasoning\n", nil);
    }
    
    return nil;
}

- (void)_appendCodexResultText:(NSString *)result status:(int)status contextPath:(NSString *)contextPath toTextView:(NSTextView *)textView {
    BOOL success = status == 0;
    NSColor *color = success ? [NSColor colorWithCalibratedRed:.24 green:.86 blue:.45 alpha:1] : [NSColor colorWithCalibratedRed:1 green:.32 blue:.32 alpha:1];
    NSString *title = success ? NSLocalizedString(@"\nCodex finished successfully\n", nil) : NSLocalizedString(@"\nCodex failed\n", nil);
    NSMutableString *text = [NSMutableString stringWithString:title];
    NSString *detail = [self _codexShortDisplayString:result maxLength:4000];
    if (detail.length) {
        [text appendFormat:@"%@\n", detail];
    } else {
        [text appendFormat:NSLocalizedString(@"No result output. Context: %@\n", nil), contextPath ?: @""];
    }
    [self _appendCodexProgressText:text color:color toTextView:textView];
}

- (NSString *)_codexShortDisplayString:(id)value maxLength:(NSUInteger)maxLength {
    if (![value isKindOfClass:[NSString class]]) {
        return @"";
    }
    NSString *text = [(NSString *)value stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (maxLength > 0 && text.length > maxLength) {
        return [[text substringToIndex:maxLength] stringByAppendingString:@"..."];
    }
    return text;
}

- (void)_showCodexStartedAlertWithContextPath:(NSString *)contextPath {
    NSAlert *alert = [NSAlert new];
    alert.alertStyle = NSAlertStyleInformational;
    alert.messageText = NSLocalizedString(@"Codex started editing", nil);
    alert.informativeText = [NSString stringWithFormat:NSLocalizedString(@"Context: %@\nA result dialog will appear when Codex finishes.", nil), contextPath];
    [alert runModal];
}

- (void)_showCodexResult:(NSString *)lastMessage output:(NSString *)output status:(int)status contextPath:(NSString *)contextPath {
    NSAlert *alert = [NSAlert new];
    alert.alertStyle = status == 0 ? NSAlertStyleInformational : NSAlertStyleWarning;
    alert.messageText = status == 0 ? NSLocalizedString(@"Codex finished", nil) : NSLocalizedString(@"Codex failed", nil);
    NSString *detail = lastMessage.length ? lastMessage : output;
    if (detail.length > 3000) {
        detail = [[detail substringToIndex:3000] stringByAppendingString:@"\n..."];
    }
    alert.informativeText = detail.length ? detail : [NSString stringWithFormat:NSLocalizedString(@"No output. Context: %@", nil), contextPath];
    [alert beginSheetModalForWindow:self.view.window completionHandler:nil];
}


@end
