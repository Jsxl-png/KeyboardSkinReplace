// 键盘皮肤替换 — 作者 Pgg
// Shared skin catalogue + preferences helpers (tweak and settings bundle).
#import <UIKit/UIKit.h>

static NSString *const kKSRPrefsDomain = @"com.pgg.keyboardskinreplace";
static NSString *const kKSRPrefsChanged = @"com.pgg.keyboardskinreplace.prefsChanged";

// One skin: id, name, category, bg, key, altKey, accent, text (hex strings),
// pattern (0 uniform, 1 alternating, 2 checker, 3 accent functions),
// deco (0 none, 1 dots, 2 stars, 3 hearts, 4 grid, 5 waves, 6 petals)
NSArray<NSDictionary *> *KSRAllSkins(void);
NSDictionary *KSRSkinWithID(NSString *skinID);
// Resolved current skin, honouring the custom colours when skinID == custom.
NSDictionary *KSRCurrentSkin(void);

UIColor *KSRColorFromHex(NSString *hex);
NSString *KSRHexFromColor(UIColor *color);
UIColor *KSRMixColors(UIColor *a, UIColor *b, CGFloat ratio);

id KSRPrefValue(NSString *key);
BOOL KSRPrefBool(NSString *key, BOOL fallback);
double KSRPrefDouble(NSString *key, double fallback);
NSString *KSRPrefString(NSString *key, NSString *fallback);
void KSRSetPrefValue(NSString *key, id value);

// Per-key overrides: layout is @"26" or @"9", identity is the key id
// (@"Q", @"2", @"shift", @"delete", @"space", @"return", ...).
// Value dict may contain @"bg" / @"text" hex strings and @"label".
NSDictionary *KSRKeyOverride(NSString *layout, NSString *identity);
void KSRSetKeyOverride(NSString *layout, NSString *identity, NSDictionary *override);
void KSRClearAllKeyOverrides(NSString *layout);

// Merged keys （连键）: several keys joined into one big key, per layout.
// Each group: {keys: [identity,...], label: NSString} (label may be empty).
NSArray<NSDictionary *> *KSRMergedGroups(NSString *layout);
void KSRSetMergedGroups(NSString *layout, NSArray<NSDictionary *> *groups);
