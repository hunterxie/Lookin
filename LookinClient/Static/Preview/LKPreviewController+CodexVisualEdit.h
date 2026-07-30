//
//  LKPreviewController+CodexVisualEdit.h
//  Lookin
//

#import "LKPreviewController.h"

@class LookinDisplayItem;

@interface LKPreviewController (CodexVisualEdit)

- (void)lk_codexVisualEditDidInitialize;
- (void)lk_codexVisualEditDidDealloc;
- (void)lk_codexVisualEditSelectedItemDidChange:(LookinDisplayItem *)item;
- (void)lk_codexVisualEditAddPreviewMenuItemsForDisplayItem:(LookinDisplayItem *)displayItem toMenu:(NSMenu *)menu;
- (void)lk_codexVisualEditScheduleMentionBadgeLayout;
- (void)lk_codexVisualEditLayoutMentionBadges;

@end
