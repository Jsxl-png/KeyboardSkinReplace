// 键盘皮肤替换 (Keyboard Skin Replace)
// 作者 Pgg · iOS 15.0 - 17.3.1 全设备 · 无根 (rootless) + 隐根 (roothide)
//
// 系统自带键盘：找到 UIKBKeyplaneView，隐藏原生键帽图层，按每个
// UIKBKeyView 的位置和显示字符重绘自己的键帽（背景花纹 + 圆角键帽 + 字符）。
// 微信输入法：在其键盘扩展进程里遍历按键按钮/视图，替换背景、圆角与字色，
// 原始颜色会被记住，关闭开关后恢复。
// 64 套内置皮肤均为程序生成的原创配色与花纹，不含第三方素材。

#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>
#import "KSRSkins.h"

#pragma mark - State

static BOOL kEnabled = YES;
static BOOL kSystemEnabled = YES;
static BOOL kWeChatEnabled = YES;
static BOOL kPatternEnabled = YES;
static double kCornerRadius = 8.0;
static double kBgAlpha = 1.0;
static BOOL kBgFollowSkin = NO;
static NSString *kCustomBgColor = nil;
static NSDictionary *kSkin = nil;
static BOOL kIsWeChatProcess = NO;
static NSTimer *kScanTimer = nil;

static void KSRLoadPrefs(void) {
    kEnabled = KSRPrefBool(@"enabled", YES);
    kSystemEnabled = KSRPrefBool(@"systemKeyboard", YES);
    kWeChatEnabled = KSRPrefBool(@"wechatKeyboard", YES);
    kPatternEnabled = KSRPrefBool(@"patternEnabled", YES);
    kCornerRadius = KSRPrefDouble(@"cornerRadius", 8.0);
    kBgAlpha = KSRPrefDouble(@"bgAlpha", 1.0);
    kBgFollowSkin = KSRPrefBool(@"bgFollowSkin", NO);
    kCustomBgColor = KSRPrefString(@"customBgColor", @"");
    kSkin = KSRCurrentSkin();
}

static BOOL KSRActive(void) {
    if (!kEnabled) return NO;
    if (!(kIsWeChatProcess ? kWeChatEnabled : kSystemEnabled)) return NO;
    // Imported skins can target only one keyboard.
    NSString *target = kSkin[@"target"];
    if ([target isEqualToString:@"system"] && kIsWeChatProcess) return NO;
    if ([target isEqualToString:@"wechat"] && !kIsWeChatProcess) return NO;
    return YES;
}

static UIColor *KSRSkinColor(NSString *key) {
    return KSRColorFromHex(kSkin[key]);
}

// Colour for a key at a grid position. special = function/space/return keys.
static UIColor *KSRKeyColor(BOOL special, BOOL accentKey, NSInteger col, NSInteger row) {
    UIColor *key = KSRSkinColor(@"key");
    UIColor *alt = KSRSkinColor(@"alt");
    UIColor *accent = KSRSkinColor(@"accent");
    if (accentKey) return accent;
    if (special) return alt;
    if (!kPatternEnabled) return KSRMixColors(key, accent, 0.35);
    NSInteger pattern = [kSkin[@"pattern"] integerValue];
    switch (pattern) {
        case 1: // alternating columns, softened accent
            return (col % 2 == 0) ? key : KSRMixColors(key, accent, 0.45);
        case 2: // checkerboard
            return ((col + row) % 2 == 0) ? key : KSRMixColors(key, accent, 0.55);
        case 3: // every third row tinted
            return (row % 3 == 2) ? KSRMixColors(key, alt, 0.8) : key;
        default:
            return key;
    }
}

#pragma mark - Background deco pattern

@interface KSRDecoView : UIView
@property (nonatomic, strong) NSDictionary *skin;
@end

@implementation KSRDecoView
- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) {
        self.userInteractionEnabled = NO;
        self.opaque = NO;
        self.backgroundColor = [UIColor clearColor];
    }
    return self;
}
- (void)setSkin:(NSDictionary *)skin {
    _skin = skin;
    [self setNeedsDisplay];
}
- (void)drawRect:(CGRect)rect {
    NSInteger deco = [self.skin[@"deco"] integerValue];
    if (deco == 0) return;
    UIColor *accent = [KSRColorFromHex(self.skin[@"accent"]) colorWithAlphaComponent:0.16];
    [accent setFill];
    [accent setStroke];
    CGFloat step = 34.0;
    for (CGFloat y = 10; y < rect.size.height + step; y += step) {
        for (CGFloat x = 10; x < rect.size.width + step; x += step) {
            CGFloat ox = x + ((int)(y / step) % 2) * step / 2;
            switch (deco) {
                case 1: // dots
                    [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(ox, y, 5, 5)] fill];
                    break;
                case 2: { // stars (plus sparkle)
                    UIBezierPath *p = [UIBezierPath bezierPath];
                    [p moveToPoint:CGPointMake(ox + 4, y)];
                    [p addLineToPoint:CGPointMake(ox + 5.5, y + 2.5)];
                    [p addLineToPoint:CGPointMake(ox + 8, y + 4)];
                    [p addLineToPoint:CGPointMake(ox + 5.5, y + 5.5)];
                    [p addLineToPoint:CGPointMake(ox + 4, y + 8)];
                    [p addLineToPoint:CGPointMake(ox + 2.5, y + 5.5)];
                    [p addLineToPoint:CGPointMake(ox, y + 4)];
                    [p addLineToPoint:CGPointMake(ox + 2.5, y + 2.5)];
                    [p closePath];
                    [p fill];
                    break;
                }
                case 3: { // hearts
                    UIBezierPath *p = [UIBezierPath bezierPath];
                    [p moveToPoint:CGPointMake(ox + 4, y + 7)];
                    [p addCurveToPoint:CGPointMake(ox, y + 2.5)
                         controlPoint1:CGPointMake(ox + 1, y + 5)
                         controlPoint2:CGPointMake(ox - 1, y + 2)];
                    [p addArcWithCenter:CGPointMake(ox + 2, y + 2) radius:2
                             startAngle:M_PI endAngle:0 clockwise:YES];
                    [p addArcWithCenter:CGPointMake(ox + 6, y + 2) radius:2
                             startAngle:M_PI endAngle:0 clockwise:YES];
                    [p addCurveToPoint:CGPointMake(ox + 4, y + 7)
                         controlPoint1:CGPointMake(ox + 9, y + 2)
                         controlPoint2:CGPointMake(ox + 7, y + 5)];
                    [p fill];
                    break;
                }
                case 4: // grid
                    UIRectFill(CGRectMake(ox, y, 14, 1));
                    UIRectFill(CGRectMake(ox, y, 1, 14));
                    break;
                case 5: { // waves
                    UIBezierPath *p = [UIBezierPath bezierPath];
                    [p moveToPoint:CGPointMake(ox - 8, y + 4)];
                    [p addCurveToPoint:CGPointMake(ox + 8, y + 4)
                         controlPoint1:CGPointMake(ox - 4, y - 2)
                         controlPoint2:CGPointMake(ox + 4, y + 10)];
                    p.lineWidth = 1.4;
                    [p stroke];
                    break;
                }
                default: // petals
                    [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(ox, y, 4, 8)] fill];
                    [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(ox - 2, y + 2, 8, 4)] fill];
                    break;
            }
        }
    }
}
@end

static const void *kKSRCapKey = &kKSRCapKey;
static const void *kKSRDecoKey = &kKSRDecoKey;
static const void *kKSROriginalKey = &kKSROriginalKey;

static UIImage *KSRImageFromOverride(NSDictionary *override) {
    NSString *b64 = override[@"image"];
    if (![b64 isKindOfClass:[NSString class]] || !b64.length) return nil;
    static NSMutableDictionary *cache = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ cache = [NSMutableDictionary dictionary]; });
    NSString *cacheKey = [NSString stringWithFormat:@"%lu-%@", (unsigned long)b64.length,
                          [b64 substringToIndex:MIN((NSUInteger)32, b64.length)]];
    UIImage *image = cache[cacheKey];
    if (!image) {
        NSData *data = [[NSData alloc] initWithBase64EncodedString:b64 options:0];
        image = data ? [UIImage imageWithData:data] : nil;
        if (image) cache[cacheKey] = image;
    }
    return image;
}

#pragma mark - System keyboard

static NSString *KSRKeyDisplayString(UIView *keyView, NSString **outName) {
    NSString *display = nil;
    NSString *represented = nil;
    NSString *name = nil;
    @try {
        id key = [keyView valueForKey:@"key"];
        if (key) {
            for (NSString *sel in @[@"displayString", @"representedString", @"name"]) {
                if ([key respondsToSelector:NSSelectorFromString(sel)]) {
                    id v = [key valueForKey:sel];
                    if ([v isKindOfClass:[NSString class]] && [v length]) {
                        if ([sel isEqualToString:@"name"]) name = v;
                        else if ([sel isEqualToString:@"representedString"]) represented = v;
                        else if (!display) display = v;
                    }
                }
            }
        }
    } @catch (__unused NSException *e) {}
    if (outName) *outName = name;
    // Stash the represented string in the name slot separator for identity use.
    if (represented.length && name.length) {
        if (outName) *outName = [NSString stringWithFormat:@"%@\x01%@", name, represented];
    } else if (represented.length && outName) {
        *outName = [NSString stringWithFormat:@"\x01%@", represented];
    }
    return display ?: represented;
}

// Stable identity for per-key customization, e.g. Q / 2 / shift / delete /
// space / return / globe / 123 / symbols.
static NSString *KSRKeyIdentity(NSString *nameAndRep, NSString *display) {
    NSArray<NSString *> *parts = [nameAndRep componentsSeparatedByString:@"\x01"];
    NSString *name = parts.count ? parts[0] : @"";
    NSString *rep = parts.count > 1 ? parts[1] : @"";
    NSString *n = [name lowercaseString] ?: @"";
    if ([n containsString:@"delete"]) return @"delete";
    if ([n containsString:@"shift"]) return @"shift";
    if ([n containsString:@"return"] || [n containsString:@"enter"]) return @"return";
    if ([n containsString:@"space"]) return @"space";
    if ([n containsString:@"globe"] || [n containsString:@"international"] ||
        [n containsString:@"nextkeyboard"]) return @"globe";
    if ([n containsString:@"emoji"]) return @"emoji";
    if ([n containsString:@"dictation"] || [n containsString:@"mic"]) return @"dictation";
    if ([n containsString:@"symbols"]) return @"symbols";
    if ([n containsString:@"numbers"] || [n containsString:@"more"] ||
        [n containsString:@"123"]) return @"123";
    if ([n containsString:@"abc"] || [n containsString:@"letters"]) return @"abc";
    if ([n containsString:@"hide"] || [n containsString:@"dismiss"]) return @"hide";
    NSString *candidate = rep.length ? rep : (display ?: @"");
    candidate = [candidate stringByTrimmingCharactersInSet:
        [NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (candidate.length == 1) return [candidate uppercaseString];
    if (candidate.length > 1) {
        unichar first = [candidate characterAtIndex:0];
        if (first >= '0' && first <= '9') return [candidate substringToIndex:1];
    }
    if ([candidate isEqualToString:@"重输"] || [candidate isEqualToString:@"清空"]) return @"clear";
    if ([candidate isEqualToString:@"表情"]) return @"emoji";
    if ([candidate isEqualToString:@"收起"] || [candidate isEqualToString:@"隐藏"]) return @"hide";
    if ([candidate isEqualToString:@"语音"]) return @"dictation";
    if ([candidate isEqualToString:@"空格"]) return @"space";
    if ([candidate isEqualToString:@"符号"]) return @"symbols";
    if ([candidate isEqualToString:@"发送"] || [candidate isEqualToString:@"完成"] ||
        [candidate isEqualToString:@"搜索"] || [candidate isEqualToString:@"换行"]) return @"return";
    return candidate;
}

// Map function-key names to a glyph we can draw ourselves.
static NSString *KSRGlyphForName(NSString *name, NSString *display) {
    name = [name componentsSeparatedByString:@"\x01"].firstObject;
    NSString *n = [name lowercaseString] ?: @"";
    if ([n containsString:@"delete"]) return @"⌫";
    if ([n containsString:@"shift"]) return @"⇧";
    if ([n containsString:@"return"] || [n containsString:@"enter"]) return display.length ? display : @"⏎";
    if ([n containsString:@"space"]) return display.length ? display : @"空格";
    if ([n containsString:@"globe"] || [n containsString:@"international"] ||
        [n containsString:@"nextkeyboard"]) return @"🌐";
    if ([n containsString:@"emoji"]) return @"😊";
    if ([n containsString:@"dictation"] || [n containsString:@"mic"]) return @"🎤";
    if ([n containsString:@"more"] || [n containsString:@"123"] ||
        [n containsString:@"numbers"] || [n containsString:@"symbols"]) return display.length ? display : @"123";
    if ([n containsString:@"abc"] || [n containsString:@"letters"]) return display.length ? display : @"ABC";
    if ([n containsString:@"hide"] || [n containsString:@"dismiss"]) return @"⌄";
    return display;
}

static BOOL KSRIsSpecialKey(NSString *name, NSString *glyph, CGRect frame, CGFloat planeWidth) {
    name = [name componentsSeparatedByString:@"\x01"].firstObject;
    NSString *n = [name lowercaseString] ?: @"";
    if ([n containsString:@"delete"] || [n containsString:@"shift"] ||
        [n containsString:@"more"] || [n containsString:@"globe"] ||
        [n containsString:@"emoji"] || [n containsString:@"international"] ||
        [n containsString:@"dictation"] || [n containsString:@"hide"] ||
        [n containsString:@"numbers"] || [n containsString:@"symbols"]) return YES;
    if (frame.size.width > planeWidth * 0.22) return YES; // space / wide keys
    return NO;
}

static BOOL KSRIsAccentKey(NSString *name, NSString *glyph) {
    name = [name componentsSeparatedByString:@"\x01"].firstObject;
    NSString *n = [name lowercaseString] ?: @"";
    if ([n containsString:@"return"] || [n containsString:@"enter"]) return YES;
    static NSSet *words = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        words = [NSSet setWithObjects:@"发送", @"完成", @"搜索", @"前往", @"换行",
                 @"加入", @"下一项", @"继续", @"确定", nil];
    });
    return glyph && [words containsObject:glyph];
}

static void KSRApplyDeco(UIView *root) {
    KSRDecoView *deco = objc_getAssociatedObject(root, kKSRDecoKey);
    if (!deco) {
        deco = [[KSRDecoView alloc] initWithFrame:root.bounds];
        deco.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        objc_setAssociatedObject(root, kKSRDecoKey, deco, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [root insertSubview:deco atIndex:0];
    }
    deco.frame = root.bounds;
    deco.skin = kSkin;
    [root sendSubviewToBack:deco];
}

static const void *kKSRBGImageKey = &kKSRBGImageKey;
static void KSRApplyBGImage(UIView *root) {
    // User-chosen whole-keyboard background picture wins over the skin's.
    NSString *customBg = KSRPrefString(@"customBgImage", @"");
    UIImage *image = KSRImageFromOverride(
        @{@"image": customBg.length ? customBg : (kSkin[@"bgImage"] ?: @"")});
    UIImageView *imageView = objc_getAssociatedObject(root, kKSRBGImageKey);
    if (!image) {
        [imageView removeFromSuperview];
        objc_setAssociatedObject(root, kKSRBGImageKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        return;
    }
    if (!imageView) {
        imageView = [[UIImageView alloc] init];
        imageView.contentMode = UIViewContentModeScaleAspectFill;
        imageView.clipsToBounds = YES;
        imageView.userInteractionEnabled = NO;
        objc_setAssociatedObject(root, kKSRBGImageKey, imageView, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [root insertSubview:imageView atIndex:0];
    }
    imageView.frame = root.bounds;
    imageView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    imageView.image = image;
    imageView.alpha = kBgAlpha;
    [root sendSubviewToBack:imageView];
}

static void KSRRemoveDeco(UIView *root) {
    KSRDecoView *deco = objc_getAssociatedObject(root, kKSRDecoKey);
    [deco removeFromSuperview];
    objc_setAssociatedObject(root, kKSRDecoKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

static void KSRStyleKeyplane(UIView *plane) {
    BOOL active = KSRActive();
    // Native split-image layers draw all caps/backgrounds at once; hide them
    // while our own caps are up, restore them when switched off.
    for (NSString *ivar in @[]) { // keep native caps/backgrounds; only recolour
        @try {
            UIView *split = [plane valueForKey:ivar];
            if ([split isKindOfClass:[UIView class]]) split.alpha = active ? 0.0 : 1.0;
        } @catch (__unused NSException *e) {}
    }
    if (!active) {
        KSRRemoveDeco(plane);
        KSRApplyBGImage(plane); // clears itself when inactive skin has no image
        {
            UIImageView *bg = objc_getAssociatedObject(plane, kKSRBGImageKey);
            [bg removeFromSuperview];
            objc_setAssociatedObject(plane, kKSRBGImageKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
        plane.backgroundColor = nil;
        for (UIView *sub in plane.subviews) {
            UIView *cap = objc_getAssociatedObject(sub, kKSRCapKey);
            [cap removeFromSuperview];
            objc_setAssociatedObject(sub, kKSRCapKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
        return;
    }

    // Whole-keyboard background stays the default colour unless the user
    // turns on 键盘背景跟随皮肤.
    plane.backgroundColor = kBgFollowSkin
        ? [(kCustomBgColor.length ? KSRColorFromHex(kCustomBgColor) : KSRSkinColor(@"bg"))
              colorWithAlphaComponent:kBgAlpha] : nil;
    // Backdrop ancestors (blur container) get the same colour so no native
    // grey frame shows around the keyplane.
    UIView *ancestor = plane.superview;
    for (int i = 0; ancestor && i < 3; i++, ancestor = ancestor.superview) {
        NSString *cls = NSStringFromClass([ancestor class]);
        if ([cls containsString:@"Keyboard"] || [cls containsString:@"Backdrop"] ||
            [cls containsString:@"InputView"] || [cls containsString:@"Peripheral"]) {
            ancestor.backgroundColor = kBgFollowSkin
                ? [(kCustomBgColor.length ? KSRColorFromHex(kCustomBgColor) : KSRSkinColor(@"bg"))
                      colorWithAlphaComponent:kBgAlpha] : nil;
        }
    }
    if (kBgFollowSkin) {
        KSRApplyBGImage(plane);
        KSRApplyDeco(plane);
        // Candidate/toolbar row background syncs with keyboard background.
        UIView *top = plane;
        for (int i = 0; i < 3 && top.superview; i++) top = top.superview;
        if (top != plane) {
            top.backgroundColor = [(kCustomBgColor.length ? KSRColorFromHex(kCustomBgColor)
                                                            : KSRSkinColor(@"bg"))
                                      colorWithAlphaComponent:kBgAlpha];
            KSRApplyBGImage(top);
        }
    } else {
        KSRRemoveDeco(plane);
        UIImageView *bg = objc_getAssociatedObject(plane, kKSRBGImageKey);
        [bg removeFromSuperview];
        objc_setAssociatedObject(plane, kKSRBGImageKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }

    CGFloat planeWidth = plane.bounds.size.width ?: [UIScreen mainScreen].bounds.size.width;
    Class keyViewClass = NSClassFromString(@"UIKBKeyView");
    NSMutableArray<UIView *> *keyViews = [NSMutableArray array];
    NSMutableArray<UIView *> *stack = [NSMutableArray arrayWithArray:plane.subviews];
    while (stack.count) {
        UIView *v = stack.lastObject;
        [stack removeLastObject];
        BOOL isKey = keyViewClass && [v isKindOfClass:keyViewClass];
        if (!isKey && v.frame.size.width > 10 && v.frame.size.height > 20 &&
            v.frame.size.width < planeWidth * 0.65 &&
            [NSStringFromClass([v class]) containsString:@"Key"] &&
            [v respondsToSelector:NSSelectorFromString(@"key")]) {
            isKey = YES; // regular 26/9 keys may use a different key-view class
        }
        if (isKey) [keyViews addObject:v];
        else if (![v isKindOfClass:[KSRDecoView class]] &&
                 ![v isKindOfClass:[UILabel class]] &&
                 ![v isKindOfClass:[UIImageView class]]) {
            [stack addObjectsFromArray:v.subviews];
        }
    }

    // Nine-grid keys are about a third of the width; 26-key keys about a tenth.
    CGFloat widthSum = 0; NSInteger widthCount = 0;
    for (UIView *kv in keyViews) {
        if (kv.frame.size.width > 10 && kv.frame.size.width < planeWidth * 0.6) {
            widthSum += kv.frame.size.width; widthCount++;
        }
    }
    BOOL nineGrid = widthCount && (widthSum / widthCount) > planeWidth / 6.5;
    NSString *layoutID = nineGrid ? @"9" : @"26";

    // Merged keys （连键）: union frame per group, first present member draws
    // one big cap across all member keys, the rest draw nothing.
    NSMutableDictionary<NSString *, NSValue *> *mergedUnion = [NSMutableDictionary dictionary];
    NSMutableDictionary<NSString *, NSDictionary *> *mergedGroupOf = [NSMutableDictionary dictionary];
    NSMutableSet<NSString *> *mergedDrawn = [NSMutableSet set];
    NSMutableArray *allGroups = [NSMutableArray array];
    for (NSString *lay in @[layoutID, @"26", @"9", @"num", @"sym"]) {
        for (NSDictionary *group in KSRMergedGroups(lay)) {
            if (![allGroups containsObject:group]) [allGroups addObject:group];
        }
    }
    for (NSDictionary *group in allGroups) {
        CGRect unionRect = CGRectNull;
        for (UIView *kv in keyViews) {
            NSString *nm = nil;
            NSString *disp = KSRKeyDisplayString(kv, &nm);
            NSString *ident = KSRKeyIdentity(nm, disp);
            if (![group[@"keys"] containsObject:ident]) continue;
            CGRect f = [kv.superview convertRect:kv.frame toView:plane];
            unionRect = CGRectIsNull(unionRect) ? f : CGRectUnion(unionRect, f);
            mergedGroupOf[ident] = group;
        }
        if (!CGRectIsNull(unionRect)) {
            mergedUnion[[group[@"keys"] componentsJoinedByString:@","]] =
                [NSValue valueWithCGRect:unionRect];
        }
    }

    for (UIView *keyView in keyViews) {
        if (CGRectIsEmpty(keyView.frame)) continue; // nine-grid centre keys may be hidden split-render views
        NSString *name = nil;
        NSString *display = KSRKeyDisplayString(keyView, &name);
        NSString *glyph = KSRGlyphForName(name, display);
        // Skip candidate-gap / spacer key views with nothing to draw and a
        // very wide frame: they are not real keys.
        if (!glyph.length && keyView.frame.size.width > planeWidth * 0.5) continue;

        CGRect frameInPlane = [keyView.superview convertRect:keyView.frame toView:plane];
        NSInteger col = (NSInteger)(CGRectGetMidX(frameInPlane) / (planeWidth / 10.0));
        NSInteger row = (NSInteger)(CGRectGetMidY(frameInPlane) / 52.0);
        BOOL special = KSRIsSpecialKey(name, glyph, frameInPlane, planeWidth);
        BOOL accent = KSRIsAccentKey(name, glyph);

        UIView *cap = objc_getAssociatedObject(keyView, kKSRCapKey);
        UILabel *label = nil;
        if (!cap) {
            cap = [[UIView alloc] init];
            cap.userInteractionEnabled = NO;
            cap.layer.shadowColor = [UIColor blackColor].CGColor;
            cap.layer.shadowOpacity = 0.12;
            cap.layer.shadowOffset = CGSizeMake(0, 1);
            cap.layer.shadowRadius = 1.0;
            label = [[UILabel alloc] init];
            label.textAlignment = NSTextAlignmentCenter;
            label.numberOfLines = 2;
            label.adjustsFontSizeToFitWidth = YES;
            label.minimumScaleFactor = 0.5;
            label.tag = 7788;
            UIImageView *imageView = [[UIImageView alloc] init];
            imageView.tag = 7789;
            imageView.contentMode = UIViewContentModeScaleAspectFill;
            imageView.clipsToBounds = YES;
            imageView.userInteractionEnabled = NO;
            [cap addSubview:imageView];
            UILabel *motif = [[UILabel alloc] init];
            motif.tag = 7791;
            motif.font = [UIFont systemFontOfSize:11];
            motif.alpha = 0.85;
            motif.userInteractionEnabled = NO;
            [cap addSubview:motif];
            [cap addSubview:label];
            objc_setAssociatedObject(keyView, kKSRCapKey, cap, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        } else {
            label = (UILabel *)[cap viewWithTag:7788];
        }
        // Cap is touch-transparent, so it can sit above the native key view;
        // the deco pattern stays at the back of the keyplane.
        if (cap.superview != plane) [plane addSubview:cap];

        NSString *identity = KSRKeyIdentity(name, display);
        NSDictionary *override = KSRKeyOverride(layoutID, identity)
            ?: KSRKeyOverride(@"num", identity)
            ?: KSRKeyOverride(@"sym", identity);
        if (!override[@"image"]) {
            NSDictionary *keyImages = kSkin[@"keyImages"];
            NSString *imported = keyImages[[NSString stringWithFormat:@"%@:%@", layoutID, identity]]
                                 ?: keyImages[identity];
            if (imported.length) {
                NSMutableDictionary *merged = [override mutableCopy] ?: [NSMutableDictionary dictionary];
                merged[@"image"] = imported;
                override = merged;
            }
        }
        NSDictionary *mergedGroup = mergedGroupOf[identity];
        BOOL mergedMemberOnly = NO;
        CGRect mergedOwnFrame = frameInPlane;
        if (mergedGroup) {
            NSString *groupKey = [mergedGroup[@"keys"] componentsJoinedByString:@","];
            cap.hidden = NO;
            if ([mergedDrawn containsObject:groupKey]) {
                // Later members: transparent cap, only their own letter
                // stays at its own spot on the joined cap (like y u i).
                mergedMemberOnly = YES;
            } else {
                [mergedDrawn addObject:groupKey];
                CGRect unionRect = [mergedUnion[groupKey] CGRectValue];
                if (!CGRectIsEmpty(unionRect)) frameInPlane = unionRect;
            }
        } else {
            cap.hidden = NO;
        }
        cap.frame = CGRectInset(frameInPlane, 3.0, 4.0);
        // Only replace the original key background colour: translucent tint
        // over the native cap, native letter/glyph stays untouched.
        cap.backgroundColor = mergedMemberOnly ? [UIColor clearColor]
            : [(override[@"bg"] ? KSRColorFromHex(override[@"bg"])
                                : KSRKeyColor(special, accent, col, row))
                  colorWithAlphaComponent:override[@"bg"] ? 0.9 : 0.78];
        cap.layer.cornerRadius = MIN(kCornerRadius, cap.frame.size.height * 0.16); // follow native keyboard key corner
        cap.layer.shadowOpacity = mergedMemberOnly ? 0.0 : 0.12;
        // Joined cap border is optional per group （可带边框可不带）.
        if (mergedGroup && !mergedMemberOnly && [mergedGroup[@"border"] boolValue]) {
            cap.layer.borderWidth = 2.0;
            cap.layer.borderColor = [mergedGroup[@"borderColor"] length]
                ? KSRColorFromHex(mergedGroup[@"borderColor"]).CGColor
                : KSRSkinColor(@"accent").CGColor;
        } else {
            cap.layer.borderWidth = 0.0;
        }
        // First member's letter stays over its own key, not centred.
        label.frame = (mergedGroup && !mergedMemberOnly)
            ? CGRectOffset(CGRectInset(mergedOwnFrame, 3.0, 4.0),
                           -cap.frame.origin.x, -cap.frame.origin.y)
            : cap.bounds;
        UIImageView *capImage = (UIImageView *)[cap viewWithTag:7789];
        UIImage *keyImage = mergedMemberOnly ? nil : KSRImageFromOverride(override);
        capImage.frame = cap.bounds;
        capImage.layer.cornerRadius = cap.layer.cornerRadius;
        capImage.image = keyImage;
        capImage.hidden = keyImage == nil;
        // The original letter/word stays on top of the picture.
        label.text = [override[@"label"] length] ? override[@"label"] : @"";
        label.textColor = override[@"text"] ? KSRColorFromHex(override[@"text"])
                        : (accent ? [UIColor whiteColor] : KSRSkinColor(@"text"));
        CGFloat fontSize = glyph.length <= 1 ? 22.0 : (glyph.length <= 3 ? 16.0 : 13.0);
        if (frameInPlane.size.height > 60) fontSize += 3.0; // nine-grid keys
        label.font = [UIFont systemFontOfSize:fontSize weight:UIFontWeightRegular];
        UILabel *motifLabel = (UILabel *)[cap viewWithTag:7791];
        motifLabel.text = mergedMemberOnly ? @"" : (kSkin[@"motif"] ?: @"");
        motifLabel.frame = CGRectMake(cap.bounds.size.width - 20, 1, 18, 16);
    }

    // Fallback: if regular keys were not found as views (split rendering),
    // draw tint caps on the native grid geometry so 26/9 always take effect.
    for (UIView *sub in [plane.subviews copy]) {
        if (sub.tag == 7795) [sub removeFromSuperview];
    }
    NSInteger glyphKeys = 0; BOOL sawLetter = NO, sawDigit = NO;
    for (UIView *kv in keyViews) {
        NSString *nm = nil; NSString *disp = KSRKeyDisplayString(kv, &nm);
        NSString *g = KSRGlyphForName(nm, disp);
        if (g.length == 1) {
            glyphKeys++;
            unichar c = [g characterAtIndex:0];
            if ((c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z')) sawLetter = YES;
            if (c >= '0' && c <= '9') sawDigit = YES;
        }
    }
    if (glyphKeys < 10) {
        CGFloat W = plane.bounds.size.width, H = plane.bounds.size.height;
        NSMutableArray<NSValue *> *rects = [NSMutableArray array];
        if (sawDigit && !sawLetter) {
            // Nine-grid centre 3x3.
            CGFloat x0 = W * 0.215, cw = W * 0.19, gap = W * 0.012;
            CGFloat rh = H / 4.0;
            for (int r = 0; r < 3; r++)
                for (int c = 0; c < 3; c++)
                    [rects addObject:[NSValue valueWithCGRect:CGRectMake(
                        x0 + c * (cw + gap), r * rh + 4, cw, rh - 8)]];
            // 0 key bottom centre.
            [rects addObject:[NSValue valueWithCGRect:CGRectMake(
                x0 + (cw + gap), 3 * rh + 4, cw, rh - 8)]];
        } else {
            // 26-key letter rows.
            CGFloat rh = H / 4.0;
            int counts[3] = {10, 9, 7};
            for (int r = 0; r < 3; r++) {
                CGFloat kw = W / 10.0;
                CGFloat x0 = (W - counts[r] * kw) / 2.0;
                if (r == 2) x0 = W * 0.15;
                for (int c = 0; c < counts[r]; c++)
                    [rects addObject:[NSValue valueWithCGRect:CGRectMake(
                        x0 + c * kw + 3, r * rh + 4, kw - 6, rh - 8)]];
            }
        }
        NSInteger idx = 0;
        for (NSValue *v in rects) {
            UIView *tint = [[UIView alloc] initWithFrame:v.CGRectValue];
            tint.tag = 7795;
            tint.userInteractionEnabled = NO;
            tint.backgroundColor = [KSRKeyColor(NO, NO, idx % 10, idx / 10)
                colorWithAlphaComponent:0.75];
            tint.layer.cornerRadius = MIN(kCornerRadius, v.CGRectValue.size.height * 0.16);
            [plane addSubview:tint];
            idx++;
        }
    }
}

#pragma mark - WeChat keyboard （微信输入法）

static void KSRRememberOriginal(UIView *view) {
    if (objc_getAssociatedObject(view, kKSROriginalKey)) return;
    NSMutableDictionary *orig = [NSMutableDictionary dictionary];
    if (view.backgroundColor) orig[@"bg"] = view.backgroundColor;
    orig[@"corner"] = @(view.layer.cornerRadius);
    orig[@"alpha"] = @(view.alpha);
    orig[@"frame"] = [NSValue valueWithCGRect:view.frame];
    if ([view isKindOfClass:[UIButton class]]) {
        UIColor *c = [(UIButton *)view titleColorForState:UIControlStateNormal];
        if (c) orig[@"title"] = c;
    }
    if ([view isKindOfClass:[UILabel class]] && [(UILabel *)view textColor]) {
        orig[@"text"] = [(UILabel *)view textColor];
    }
    if ([view isKindOfClass:[UIButton class]]) {
        NSString *t = [(UIButton *)view titleForState:UIControlStateNormal];
        if (t) orig[@"titleText"] = t;
        UIImage *bgImage = [(UIButton *)view backgroundImageForState:UIControlStateNormal];
        if (bgImage) orig[@"bgImage"] = bgImage;
    }
    if ([view isKindOfClass:[UILabel class]] && [(UILabel *)view text]) {
        orig[@"labelText"] = [(UILabel *)view text];
    }
    objc_setAssociatedObject(view, kKSROriginalKey, orig, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

static void KSRRestoreOriginal(UIView *view) {
    NSDictionary *orig = objc_getAssociatedObject(view, kKSROriginalKey);
    if (!orig) return;
    view.backgroundColor = orig[@"bg"];
    view.layer.cornerRadius = [orig[@"corner"] doubleValue];
    if (orig[@"alpha"]) view.alpha = [orig[@"alpha"] doubleValue];
    if (orig[@"frame"]) view.frame = [orig[@"frame"] CGRectValue];
    view.layer.zPosition = 0;
    view.layer.borderWidth = 0.0;
    if ([view isKindOfClass:[UIButton class]] && orig[@"title"]) {
        [(UIButton *)view setTitleColor:orig[@"title"] forState:UIControlStateNormal];
    }
    if ([view isKindOfClass:[UILabel class]] && orig[@"text"]) {
        [(UILabel *)view setTextColor:orig[@"text"]];
    }
    if ([view isKindOfClass:[UIButton class]]) {
        if (orig[@"titleText"]) {
            [(UIButton *)view setTitle:orig[@"titleText"] forState:UIControlStateNormal];
        }
        [(UIButton *)view setBackgroundImage:orig[@"bgImage"]
                                    forState:UIControlStateNormal];
        [[view viewWithTag:7790] removeFromSuperview];
    }
    if ([view isKindOfClass:[UILabel class]] && orig[@"labelText"]) {
        [(UILabel *)view setText:orig[@"labelText"]];
    }
    objc_setAssociatedObject(view, kKSROriginalKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

static BOOL KSRViewLooksLikeKey(UIView *view, CGFloat rootWidth) {
    CGRect f = view.frame;
    if (f.size.width < 24 || f.size.width > rootWidth * 0.85) return NO;
    if (f.size.height < 24 || f.size.height > 130) return NO;
    if ([view isKindOfClass:[UIButton class]]) return YES;
    // Custom key views: solid background + a label or image inside.
    BOOL hasContent = NO;
    for (UIView *sub in view.subviews) {
        if ([sub isKindOfClass:[UILabel class]] || [sub isKindOfClass:[UIImageView class]]) {
            hasContent = YES;
            break;
        }
    }
    if (!hasContent) return NO;
    // WeChat key views may have clear/pattern backgrounds; content is enough.
    return YES;
}

static NSString *KSRButtonTitle(UIView *view) {
    if ([view isKindOfClass:[UIButton class]]) {
        NSString *t = [(UIButton *)view titleForState:UIControlStateNormal];
        if (t.length) return t;
    }
    for (UIView *sub in view.subviews) {
        if ([sub isKindOfClass:[UILabel class]] && [(UILabel *)sub text].length) {
            return [(UILabel *)sub text];
        }
    }
    return nil;
}


// Union (in root coordinates) of the original frames of merged-group member
// keys in the WeChat keyboard; CGRectNull when fewer than two are found.
static CGRect KSRWeChatMergedUnion(UIView *root, NSArray *members, CGFloat rootWidth) {
    CGRect unionRect = CGRectNull;
    NSInteger found = 0;
    NSMutableArray<UIView *> *stack = [NSMutableArray arrayWithObject:root];
    NSInteger guard = 0;
    while (stack.count && guard++ < 4000) {
        UIView *view = stack.lastObject;
        [stack removeLastObject];
        [stack addObjectsFromArray:view.subviews];
        if (view == root || !KSRViewLooksLikeKey(view, rootWidth)) continue;
        NSString *identity = KSRKeyIdentity(nil, KSRButtonTitle(view));
        if (![members containsObject:identity]) continue;
        NSDictionary *orig = objc_getAssociatedObject(view, kKSROriginalKey);
        CGRect frame = orig[@"frame"] ? [orig[@"frame"] CGRectValue] : view.frame;
        CGRect inRoot = [view.superview convertRect:frame toView:root];
        unionRect = CGRectIsNull(unionRect) ? inRoot : CGRectUnion(unionRect, inRoot);
        found++;
    }
    return found >= 2 ? unionRect : CGRectNull;
}

static void KSRStyleWeChatRoot(UIView *root) {
    BOOL active = KSRActive();
    CGFloat rootWidth = root.bounds.size.width ?: [UIScreen mainScreen].bounds.size.width;
    NSMutableArray<UIView *> *stack = [NSMutableArray arrayWithObject:root];
    NSInteger guard = 0;
    while (stack.count && guard++ < 4000) {
        UIView *view = stack.lastObject;
        [stack removeLastObject];
        if ([view isKindOfClass:[KSRDecoView class]]) continue;
        [stack addObjectsFromArray:view.subviews];

        if (!active) {
            KSRRestoreOriginal(view);
            continue;
        }
        CGRect frameInRoot = [view.superview convertRect:view.frame toView:root];
        if (view == root || (frameInRoot.size.width >= rootWidth * 0.9 &&
                             frameInRoot.size.height >= 40)) {
            // Keyboard background / toolbar / candidate bar containers.
            if (view.backgroundColor || view == root) {
                KSRRememberOriginal(view);
                if (kBgFollowSkin) {
                    view.backgroundColor = [(kCustomBgColor.length ? KSRColorFromHex(kCustomBgColor)
                                                                   : KSRSkinColor(@"bg"))
                                               colorWithAlphaComponent:kBgAlpha];
                }
            }
            continue;
        }
        if (KSRViewLooksLikeKey(view, rootWidth)) {
            NSString *title = KSRButtonTitle(view);
            BOOL accent = KSRIsAccentKey(nil, title);
            BOOL special = frameInRoot.size.width > rootWidth * 0.22 ||
                           (title.length > 1 && ![title isEqualToString:@"空格"]);
            NSInteger col = (NSInteger)(CGRectGetMidX(frameInRoot) / (rootWidth / 10.0));
            NSInteger row = (NSInteger)(CGRectGetMidY(frameInRoot) / 52.0);
            // Per-key override: layout by key width, identity by title.
            NSString *layoutID = frameInRoot.size.width > rootWidth / 6.5 ? @"9" : @"26";
            NSString *identity = KSRKeyIdentity(nil, title);
            NSDictionary *override = KSRKeyOverride(layoutID, identity)
                ?: KSRKeyOverride([layoutID isEqualToString:@"9"] ? @"26" : @"9", identity)
                ?: KSRKeyOverride(@"num", identity)
            ?: KSRKeyOverride(@"sym", identity);
            if (!override[@"image"]) {
                NSDictionary *keyImages = kSkin[@"keyImages"];
                NSString *imported = keyImages[[NSString stringWithFormat:@"%@:%@", layoutID, identity]]
                                     ?: keyImages[identity];
                if (imported.length) {
                    NSMutableDictionary *merged = [override mutableCopy] ?: [NSMutableDictionary dictionary];
                    merged[@"image"] = imported;
                    override = merged;
                }
            }
            // Merged keys （连键）: non-first members hide, first stretches
            // across the union of the group (original frames, no growth).
            NSDictionary *mergedGroup = nil;
            for (NSString *lay in @[layoutID, [layoutID isEqualToString:@"9"] ? @"26" : @"9", @"num", @"sym"]) {
                for (NSDictionary *group in KSRMergedGroups(lay)) {
                    if ([group[@"keys"] containsObject:identity]) mergedGroup = group;
                }
                if (mergedGroup) break;
            }
            KSRRememberOriginal(view);
            if (mergedGroup) {
                NSArray *members = mergedGroup[@"keys"];
                if (![members.firstObject isEqualToString:identity]) {
                    // Letter stays at its own spot; joined cap is behind.
                    view.alpha = 1.0;
                    view.backgroundColor = [UIColor clearColor];
                    view.layer.borderWidth = 0.0;
                    if ([view isKindOfClass:[UIButton class]]) {
                        [(UIButton *)view setBackgroundImage:nil
                                                    forState:UIControlStateNormal];
                    }
                    [[view viewWithTag:7790] removeFromSuperview];
                    continue;
                }
                view.alpha = 1.0;
                view.layer.zPosition = -1;
                if ([mergedGroup[@"border"] boolValue]) {
                    view.layer.borderWidth = 2.0;
                    view.layer.borderColor = [mergedGroup[@"borderColor"] length]
                        ? KSRColorFromHex(mergedGroup[@"borderColor"]).CGColor
                        : KSRSkinColor(@"accent").CGColor;
                } else {
                    view.layer.borderWidth = 0.0;
                }
                CGRect unionRect = KSRWeChatMergedUnion(root, members, rootWidth);
                if (!CGRectIsNull(unionRect) && view.superview) {
                    view.frame = [root convertRect:unionRect toView:view.superview];
                }
                if ([mergedGroup[@"label"] length]) {
                    NSMutableDictionary *merged = [override mutableCopy]
                        ?: [NSMutableDictionary dictionary];
                    merged[@"label"] = mergedGroup[@"label"];
                    override = merged;
                }
            }
            view.hidden = NO;
            view.alpha = 1.0;
            view.backgroundColor = override[@"bg"] ? KSRColorFromHex(override[@"bg"])
                                                   : KSRKeyColor(special, accent, col, row);
            view.layer.cornerRadius = MIN(kCornerRadius, view.frame.size.height * 0.16);
            view.layer.masksToBounds = YES;
            UIColor *textColor = override[@"text"] ? KSRColorFromHex(override[@"text"])
                               : (accent ? [UIColor whiteColor] : KSRSkinColor(@"text"));
            UIImage *keyImage = KSRImageFromOverride(override);
            if ([view isKindOfClass:[UIButton class]]) {
                [(UIButton *)view setTitleColor:textColor forState:UIControlStateNormal];
                if ([override[@"label"] length]) {
                    [(UIButton *)view setTitle:override[@"label"] forState:UIControlStateNormal];
                }
                // Otherwise the original title stays visible over the picture.
                [(UIButton *)view setBackgroundImage:keyImage
                                            forState:UIControlStateNormal];
                view.tintColor = textColor;
            } else if (keyImage) {
                UIImageView *imageView = (UIImageView *)[view viewWithTag:7790];
                if (!imageView) {
                    imageView = [[UIImageView alloc] init];
                    imageView.tag = 7790;
                    imageView.contentMode = UIViewContentModeScaleAspectFill;
                    imageView.clipsToBounds = YES;
                    imageView.userInteractionEnabled = NO;
                    [view insertSubview:imageView atIndex:0];
                }
                imageView.frame = view.bounds;
                imageView.layer.cornerRadius = kCornerRadius;
                imageView.image = keyImage;
            } else {
                [[view viewWithTag:7790] removeFromSuperview];
            }
            for (UIView *sub in view.subviews) {
                if ([sub isKindOfClass:[UILabel class]]) {
                    KSRRememberOriginal(sub);
                    [(UILabel *)sub setTextColor:textColor];
                    if ([override[@"label"] length] &&
                        [(UILabel *)sub text].length <= 4) {
                        [(UILabel *)sub setText:override[@"label"]];
                    }
                } else if ([sub isKindOfClass:[UIImageView class]]) {
                    sub.tintColor = textColor;
                }
            }
        } else if ([view isKindOfClass:[UILabel class]]) {
            // Candidate words / toolbar labels.
            KSRRememberOriginal(view);
            [(UILabel *)view setTextColor:KSRSkinColor(@"text")];
        }
    }
    if (active && kBgFollowSkin) {
        KSRApplyBGImage(root);
        KSRApplyDeco(root);
    } else {
        KSRRemoveDeco(root);
        UIImageView *bg = objc_getAssociatedObject(root, kKSRBGImageKey);
        [bg removeFromSuperview];
        objc_setAssociatedObject(root, kKSRBGImageKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
}

#pragma mark - Scanning

static void KSRScan(void) {
    if (!kSkin) KSRLoadPrefs();
    @try {
        NSArray<UIWindow *> *windows = [UIApplication sharedApplication].windows;
        for (UIWindow *window in windows) {
            if (window.hidden) continue;
            if (kIsWeChatProcess) {
                // The keyboard extension's window hosts the keyboard view;
                // style its largest subview so the deco pattern is visible.
                if (window.bounds.size.height > 120) {
                    KSRStyleWeChatRoot(window);
                }
                continue;
            }
            NSMutableArray<UIView *> *stack = [NSMutableArray arrayWithArray:window.subviews];
            NSInteger guard = 0;
            while (stack.count && guard++ < 3000) {
                UIView *view = stack.lastObject;
                [stack removeLastObject];
                NSString *cls = NSStringFromClass([view class]);
                if ([cls isEqualToString:@"UIKBKeyplaneView"]) {
                    KSRStyleKeyplane(view);
                } else if (![view isKindOfClass:[KSRDecoView class]]) {
                    [stack addObjectsFromArray:view.subviews];
                }
            }
        }
    } @catch (__unused NSException *e) {}
}

static void KSRPrefsChanged(CFNotificationCenterRef center, void *observer,
                            CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    dispatch_async(dispatch_get_main_queue(), ^{
        KSRLoadPrefs();
        KSRScan();
    });
}

#pragma mark - Hooks

%hook UIKBKeyplaneView
- (void)layoutSubviews {
    %orig;
    if (!kIsWeChatProcess) {
        dispatch_async(dispatch_get_main_queue(), ^{ KSRStyleKeyplane((UIView *)self); });
    }
}
%end

%hook UIInputView
- (void)layoutSubviews {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{ KSRScan(); });
}
%end

%ctor {
    @autoreleasepool {
        NSString *bundleID = [[NSBundle mainBundle] bundleIdentifier] ?: @"";
        NSString *path = [[NSBundle mainBundle] bundlePath] ?: @"";
        kIsWeChatProcess = [bundleID containsString:@"wetype"] ||
                           [path containsString:@"wetype"] ||
                           [path containsString:@"WeType"];
        KSRLoadPrefs();
        CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(), NULL,
            KSRPrefsChanged, (__bridge CFStringRef)kKSRPrefsChanged, NULL,
            CFNotificationSuspensionBehaviorDeliverImmediately);
        dispatch_async(dispatch_get_main_queue(), ^{
            // Lightweight rescan: catches keyboard show/hide, layout switches
            // (26键/九宫格/符号/表情) and live skin changes. The scan bails
            // out quickly when no keyboard is on screen.
            kScanTimer = [NSTimer scheduledTimerWithTimeInterval:0.45 repeats:YES
                block:^(__unused NSTimer *timer) { KSRScan(); }];
            [[NSNotificationCenter defaultCenter] addObserverForName:UIKeyboardDidShowNotification
                object:nil queue:[NSOperationQueue mainQueue]
                usingBlock:^(__unused NSNotification *note) {
                    KSRLoadPrefs();
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.08 * NSEC_PER_SEC)),
                                   dispatch_get_main_queue(), ^{ KSRScan(); });
                }];
        });
    }
}
