// 键盘皮肤替换 设置面板 — 作者 Pgg
// 布局参考视频：总开关 / 选择皮肤 / 系统键盘 / 微信输入法 / 自定义 / 试用键盘。
// 皮肤列表带搜索与程序绘制的预览图，点进皮肤可切换 26键/九宫格 预览并应用。
#import "KSRPrefController.h"
#import <UIKit/UIKit.h>
#import <PhotosUI/PhotosUI.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>
#import "KSRSkins.h"

#pragma mark - Mini keyboard preview (drawn, no image assets)

@interface KSRPreviewView : UIView
@property (nonatomic, strong) NSDictionary *skin;
@property (nonatomic) BOOL nineGrid;
@end

@implementation KSRPreviewView
- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) {
        self.backgroundColor = [UIColor clearColor];
        self.userInteractionEnabled = NO;
    }
    return self;
}
- (void)setSkin:(NSDictionary *)skin { _skin = skin; [self setNeedsDisplay]; }
- (void)setNineGrid:(BOOL)nineGrid { _nineGrid = nineGrid; [self setNeedsDisplay]; }

- (void)drawRect:(CGRect)rect {
    NSDictionary *skin = self.skin ?: KSRCurrentSkin();
    UIColor *bg = KSRColorFromHex(skin[@"bg"]);
    UIColor *key = KSRColorFromHex(skin[@"key"]);
    UIColor *alt = KSRColorFromHex(skin[@"alt"]);
    UIColor *accent = KSRColorFromHex(skin[@"accent"]);
    UIColor *text = KSRColorFromHex(skin[@"text"]);
    NSInteger pattern = [skin[@"pattern"] integerValue];
    BOOL patternOn = KSRPrefBool(@"patternEnabled", YES);
    CGFloat radius = MIN(KSRPrefDouble(@"cornerRadius", 8.0), 12.0);

    UIBezierPath *bgPath = [UIBezierPath bezierPathWithRoundedRect:rect cornerRadius:10];
    [bg setFill];
    [bgPath fill];
    [bgPath addClip];

    // Deco dots/stars in the background, same spirit as the real keyboard.
    NSInteger deco = [skin[@"deco"] integerValue];
    if (deco > 0) {
        [[accent colorWithAlphaComponent:0.18] setFill];
        for (CGFloat y = 8; y < rect.size.height; y += 26) {
            for (CGFloat x = 8; x < rect.size.width; x += 26) {
                CGFloat ox = x + ((int)(y / 26) % 2) * 13;
                if (deco == 3) { // heart-ish pair of circles
                    [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(ox, y, 4, 4)] fill];
                    [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(ox + 3, y, 4, 4)] fill];
                } else if (deco == 4) {
                    UIRectFill(CGRectMake(ox, y, 10, 1));
                    UIRectFill(CGRectMake(ox, y, 1, 10));
                } else {
                    [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(ox, y, 4, 4)] fill];
                }
            }
        }
    }

    NSArray<NSArray<NSString *> *> *rows = self.nineGrid
        ? @[@[@"1", @"2 ABC", @"3 DEF"], @[@"4 GHI", @"5 JKL", @"6 MNO"],
            @[@"7 PQRS", @"8 TUV", @"9 WXYZ"], @[@"符号", @"0", @"⌫"]]
        : @[@[@"Q", @"W", @"E", @"R", @"T", @"Y", @"U", @"I", @"O", @"P"],
            @[@"A", @"S", @"D", @"F", @"G", @"H", @"J", @"K", @"L"],
            @[@"⇧", @"Z", @"X", @"C", @"V", @"B", @"N", @"M", @"⌫"],
            @[@"123", @"🌐", @"空格", @"发送"]];
    CGFloat pad = 6.0, gap = 4.0;
    CGFloat rowH = (rect.size.height - pad * 2 - gap * (rows.count - 1)) / rows.count;
    NSDictionary *attrs = @{NSFontAttributeName: [UIFont systemFontOfSize:MIN(15, rowH * 0.42)],
                            NSForegroundColorAttributeName: text};
    NSDictionary *accentAttrs = @{NSFontAttributeName: [UIFont systemFontOfSize:MIN(14, rowH * 0.4)],
                                  NSForegroundColorAttributeName: [UIColor whiteColor]};
    for (NSUInteger r = 0; r < rows.count; r++) {
        NSArray<NSString *> *row = rows[r];
        // Last row: space bar is wide, send key is accent.
        NSMutableArray<NSNumber *> *weights = [NSMutableArray array];
        for (NSString *title in row) {
            double w = 1.0;
            if ([title isEqualToString:@"空格"]) w = 4.2;
            else if ([title isEqualToString:@"发送"] || [title isEqualToString:@"123"]) w = 1.7;
            [weights addObject:@(w)];
        }
        double total = 0;
        for (NSNumber *w in weights) total += w.doubleValue;
        CGFloat unit = (rect.size.width - pad * 2 - gap * (row.count - 1)) / total;
        CGFloat x = pad;
        CGFloat y = pad + r * (rowH + gap);
        if (!self.nineGrid && r == 1) x += unit * 0.5;
        for (NSUInteger c = 0; c < row.count; c++) {
            NSString *title = row[c];
            CGFloat w = unit * weights[c].doubleValue;
            BOOL isAccent = [title isEqualToString:@"发送"];
            BOOL isSpecial = [title isEqualToString:@"⇧"] || [title isEqualToString:@"⌫"] ||
                             [title isEqualToString:@"123"] || [title isEqualToString:@"🌐"] ||
                             [title isEqualToString:@"符号"];
            UIColor *fill = key;
            if (isAccent) fill = accent;
            else if (isSpecial) fill = alt;
            else if (patternOn && pattern == 1 && c % 2 == 1) fill = KSRMixColors(key, accent, 0.45);
            else if (patternOn && pattern == 2 && (c + r) % 2 == 1) fill = KSRMixColors(key, accent, 0.55);
            else if (patternOn && pattern == 3 && r % 3 == 2) fill = KSRMixColors(key, alt, 0.8);
            CGRect keyRect = CGRectMake(x, y, w, rowH);
            [fill setFill];
            [[UIBezierPath bezierPathWithRoundedRect:keyRect
                                        cornerRadius:MIN(radius, rowH / 3)] fill];
            // Per-key custom picture, if the user set one.
            NSString *identity = title;
            if ([title isEqualToString:@"空格"]) identity = @"space";
            else if ([title isEqualToString:@"发送"]) identity = @"return";
            else if ([title isEqualToString:@"⇧"]) identity = @"shift";
            else if ([title isEqualToString:@"⌫"]) identity = @"delete";
            else if ([title isEqualToString:@"🌐"]) identity = @"globe";
            else if ([title isEqualToString:@"符号"]) identity = @"symbols";
            else if (title.length > 1 && isdigit([title characterAtIndex:0]))
                identity = [title substringToIndex:1];
            CGContextSaveGState(UIGraphicsGetCurrentContext());
            NSDictionary *keyOverride = KSRKeyOverride(self.nineGrid ? @"9" : @"26", identity);
            NSString *b64 = keyOverride[@"image"];
            if ([b64 isKindOfClass:[NSString class]] && b64.length) {
                NSData *data = [[NSData alloc] initWithBase64EncodedString:b64 options:0];
                UIImage *image = data ? [UIImage imageWithData:data] : nil;
                if (image) {
                    [[UIBezierPath bezierPathWithRoundedRect:keyRect
                                                cornerRadius:MIN(radius, rowH / 3)] addClip];
                    [image drawInRect:keyRect];
                }
            }
            CGContextRestoreGState(UIGraphicsGetCurrentContext());
            if ([keyOverride[@"label"] length]) title = keyOverride[@"label"];
            CGSize ts = [title sizeWithAttributes:isAccent ? accentAttrs : attrs];
            [title drawAtPoint:CGPointMake(x + (w - ts.width) / 2, y + (rowH - ts.height) / 2)
                withAttributes:isAccent ? accentAttrs : attrs];
            // Theme motif material in the key corner, like the video themes.
            NSString *motif = skin[@"motif"];
            if (motif.length && w > 26) {
                [motif drawAtPoint:CGPointMake(x + w - 17, y + 1)
                    withAttributes:@{NSFontAttributeName: [UIFont systemFontOfSize:11]}];
            }
            x += w + gap;
        }
    }
}
@end

#pragma mark - Skin preview + apply

@interface KSRSkinPreviewController : UIViewController
@property (nonatomic, strong) NSDictionary *skin;
@end

@implementation KSRSkinPreviewController {
    KSRPreviewView *_preview;
    UISegmentedControl *_layoutSeg;
    UILabel *_appliedLabel;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.skin[@"name"];
    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];

    _layoutSeg = [[UISegmentedControl alloc] initWithItems:@[@"26键", @"九宫格"]];
    _layoutSeg.selectedSegmentIndex = 0;
    [_layoutSeg addTarget:self action:@selector(layoutChanged)
         forControlEvents:UIControlEventValueChanged];
    _layoutSeg.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:_layoutSeg];

    _preview = [[KSRPreviewView alloc] initWithFrame:CGRectZero];
    _preview.skin = self.skin;
    _preview.translatesAutoresizingMaskIntoConstraints = NO;
    _preview.layer.cornerRadius = 12;
    _preview.layer.masksToBounds = YES;
    [self.view addSubview:_preview];

    UILabel *info = [[UILabel alloc] init];
    info.text = [NSString stringWithFormat:@"%@ · %@\n应用后系统键盘与微信输入法立即换上这套皮肤，无需注销。",
                 self.skin[@"name"], self.skin[@"category"]];
    info.numberOfLines = 0;
    info.textAlignment = NSTextAlignmentCenter;
    info.font = [UIFont systemFontOfSize:14];
    info.textColor = [UIColor secondaryLabelColor];
    info.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:info];

    UIButton *apply = [UIButton buttonWithType:UIButtonTypeSystem];
    [apply setTitle:@"应用此皮肤" forState:UIControlStateNormal];
    apply.titleLabel.font = [UIFont boldSystemFontOfSize:17];
    [apply setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    apply.backgroundColor = KSRColorFromHex(self.skin[@"accent"]);
    apply.layer.cornerRadius = 12;
    [apply addTarget:self action:@selector(applySkin) forControlEvents:UIControlEventTouchUpInside];
    apply.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:apply];

    _appliedLabel = [[UILabel alloc] init];
    _appliedLabel.textAlignment = NSTextAlignmentCenter;
    _appliedLabel.font = [UIFont systemFontOfSize:14];
    _appliedLabel.textColor = [UIColor systemGreenColor];
    _appliedLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:_appliedLabel];
    [self refreshApplied];

    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [_layoutSeg.topAnchor constraintEqualToAnchor:safe.topAnchor constant:16],
        [_layoutSeg.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [_layoutSeg.widthAnchor constraintEqualToConstant:200],
        [_preview.topAnchor constraintEqualToAnchor:_layoutSeg.bottomAnchor constant:16],
        [_preview.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:16],
        [_preview.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-16],
        [_preview.heightAnchor constraintEqualToAnchor:_preview.widthAnchor multiplier:0.62],
        [info.topAnchor constraintEqualToAnchor:_preview.bottomAnchor constant:16],
        [info.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:24],
        [info.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-24],
        [apply.topAnchor constraintEqualToAnchor:info.bottomAnchor constant:20],
        [apply.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [apply.widthAnchor constraintEqualToConstant:220],
        [apply.heightAnchor constraintEqualToConstant:50],
        [_appliedLabel.topAnchor constraintEqualToAnchor:apply.bottomAnchor constant:12],
        [_appliedLabel.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
    ]];
}
- (void)layoutChanged {
    _preview.nineGrid = (_layoutSeg.selectedSegmentIndex == 1);
}
- (void)refreshApplied {
    BOOL current = [KSRPrefString(@"skinID", @"custom") isEqualToString:self.skin[@"id"]];
    _appliedLabel.text = current ? @"✓ 当前正在使用这套皮肤" : @"";
}
- (void)applySkin {
    KSRSetPrefValue(@"skinID", self.skin[@"id"]);
    KSRSetPrefValue(@"enabled", @YES);
    [self refreshApplied];
    _appliedLabel.text = @"✓ 已应用，打开任意输入框看看新键盘";
}
@end

#pragma mark - Skin list (64 built-in + custom)

@interface KSRSkinListController () <UITableViewDataSource, UITableViewDelegate, UISearchResultsUpdating>
@end

@implementation KSRSkinListController {
    UITableView *_table;
    NSArray<NSDictionary *> *_filtered;
    UISearchController *_search;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"选择皮肤";
    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];
    _filtered = KSRAllSkins();
    _table = [[UITableView alloc] initWithFrame:self.view.bounds style:UITableViewStyleInsetGrouped];
    _table.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _table.dataSource = self;
    _table.delegate = self;
    _table.rowHeight = 92;
    [self.view addSubview:_table];

    _search = [[UISearchController alloc] initWithSearchResultsController:nil];
    _search.searchResultsUpdater = self;
    _search.obscuresBackgroundDuringPresentation = NO;
    _search.searchBar.placeholder = @"搜索皮肤（共 64 套）";
    self.navigationItem.searchController = _search;
    self.navigationItem.hidesSearchBarWhenScrolling = NO;
}
- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [_table reloadData];
}
- (void)updateSearchResultsForSearchController:(UISearchController *)searchController {
    NSString *q = searchController.searchBar.text ?: @"";
    if (!q.length) {
        _filtered = KSRAllSkins();
    } else {
        NSMutableArray *hits = [NSMutableArray array];
        for (NSDictionary *skin in KSRAllSkins()) {
            if ([skin[@"name"] containsString:q] || [skin[@"category"] containsString:q]) {
                [hits addObject:skin];
            }
        }
        _filtered = hits;
    }
    [_table reloadData];
}
- (NSArray<NSDictionary *> *)importedSkins {
    NSArray *skins = KSRPrefValue(@"importedSkins");
    return [skins isKindOfClass:[NSArray class]] ? skins : @[];
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 3; }
- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (section == 0) return @"我的";
    if (section == 1) return [NSString stringWithFormat:@"导入的皮肤（%lu 套）",
                               (unsigned long)[self importedSkins].count];
    return [NSString stringWithFormat:@"内置皮肤（%lu 套）", (unsigned long)_filtered.count];
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0) return 1;
    if (section == 1) return (NSInteger)[self importedSkins].count;
    return (NSInteger)_filtered.count;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *reuse = @"skin";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:reuse];
    if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle
                                              reuseIdentifier:reuse];
    for (UIView *sub in [cell.contentView.subviews copy]) {
        if ([sub isKindOfClass:[KSRPreviewView class]]) [sub removeFromSuperview];
    }
    NSDictionary *skin = indexPath.section == 0 ? KSRCurrentSkin()
        : (indexPath.section == 1 ? [self importedSkins][indexPath.row]
                                  : _filtered[indexPath.row]);
    if (indexPath.section == 0) {
        NSMutableDictionary *custom = [KSRSkinWithID(@"skin01") mutableCopy];
        custom[@"id"] = @"custom";
        custom[@"name"] = @"我的自定义";
        custom[@"category"] = @"自定义颜色";
        custom[@"bg"] = KSRPrefString(@"customBg", @"F7E8D8");
        custom[@"key"] = KSRPrefString(@"customKey", @"FFF9F0");
        custom[@"alt"] = KSRPrefString(@"customAlt", @"F3D9BE");
        custom[@"accent"] = KSRPrefString(@"customAccent", @"E8A87C");
        custom[@"text"] = KSRPrefString(@"customText", @"6B4A2F");
        skin = custom;
    }
    KSRPreviewView *preview = [[KSRPreviewView alloc]
        initWithFrame:CGRectMake(16, 10, 132, 72)];
    preview.skin = skin;
    preview.layer.cornerRadius = 8;
    preview.layer.masksToBounds = YES;
    [cell.contentView addSubview:preview];
    cell.textLabel.text = [NSString stringWithFormat:@"                %@", skin[@"name"]];
    cell.detailTextLabel.text = [NSString stringWithFormat:@"                %@", skin[@"category"]];
    cell.detailTextLabel.textColor = [UIColor secondaryLabelColor];
    BOOL current = [KSRPrefString(@"skinID", @"custom") isEqualToString:skin[@"id"]];
    cell.accessoryType = current ? UITableViewCellAccessoryCheckmark
                                 : UITableViewCellAccessoryDisclosureIndicator;
    return cell;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    UITableViewCell *cell = [tableView cellForRowAtIndexPath:indexPath];
    (void)cell;
    NSDictionary *skin;
    if (indexPath.section == 1) {
        skin = [self importedSkins][indexPath.row];
    } else if (indexPath.section == 0) {
        NSMutableDictionary *custom = [KSRSkinWithID(@"skin01") mutableCopy];
        custom[@"id"] = @"custom";
        custom[@"name"] = @"我的自定义";
        custom[@"category"] = @"自定义颜色";
        custom[@"bg"] = KSRPrefString(@"customBg", @"F7E8D8");
        custom[@"key"] = KSRPrefString(@"customKey", @"FFF9F0");
        custom[@"alt"] = KSRPrefString(@"customAlt", @"F3D9BE");
        custom[@"accent"] = KSRPrefString(@"customAccent", @"E8A87C");
        custom[@"text"] = KSRPrefString(@"customText", @"6B4A2F");
        skin = custom;
    } else {
        skin = _filtered[indexPath.row];
    }
    KSRSkinPreviewController *preview = [[KSRSkinPreviewController alloc] init];
    preview.skin = skin;
    [self.navigationController pushViewController:preview animated:YES];
}
@end

#pragma mark - Custom colours

@interface KSRCustomController () <UITableViewDataSource, UITableViewDelegate>
@end

@implementation KSRCustomController {
    UITableView *_table;
    KSRPreviewView *_preview;
    NSArray<NSArray<NSString *> *> *_rows; // title, prefKey, defaultHex
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"自定义皮肤";
    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];
    _rows = @[@[@"键盘背景", @"customBg", @"F7E8D8"],
              @[@"键帽颜色", @"customKey", @"FFF9F0"],
              @[@"功能键颜色", @"customAlt", @"F3D9BE"],
              @[@"发送键颜色", @"customAccent", @"E8A87C"],
              @[@"文字颜色", @"customText", @"6B4A2F"]];

    _preview = [[KSRPreviewView alloc] initWithFrame:CGRectMake(16, 16,
        self.view.bounds.size.width - 32, (self.view.bounds.size.width - 32) * 0.55)];
    _preview.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    _preview.layer.cornerRadius = 12;
    _preview.layer.masksToBounds = YES;
    [self refreshPreview];

    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0,
        self.view.bounds.size.width, _preview.frame.size.height + 32)];
    [header addSubview:_preview];

    _table = [[UITableView alloc] initWithFrame:self.view.bounds style:UITableViewStyleInsetGrouped];
    _table.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _table.dataSource = self;
    _table.delegate = self;
    _table.tableHeaderView = header;
    [self.view addSubview:_table];

    UIButton *apply = [UIButton buttonWithType:UIButtonTypeSystem];
    [apply setTitle:@"应用自定义皮肤" forState:UIControlStateNormal];
    apply.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    [apply setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    apply.backgroundColor = [UIColor systemBlueColor];
    apply.layer.cornerRadius = 12;
    apply.frame = CGRectMake(24, self.view.bounds.size.height - 96,
                             self.view.bounds.size.width - 48, 50);
    apply.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleTopMargin;
    [apply addTarget:self action:@selector(applyCustom) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:apply];
}
- (void)refreshPreview {
    NSMutableDictionary *skin = [KSRSkinWithID(@"skin01") mutableCopy];
    skin[@"bg"] = KSRPrefString(@"customBg", @"F7E8D8");
    skin[@"key"] = KSRPrefString(@"customKey", @"FFF9F0");
    skin[@"alt"] = KSRPrefString(@"customAlt", @"F3D9BE");
    skin[@"accent"] = KSRPrefString(@"customAccent", @"E8A87C");
    skin[@"text"] = KSRPrefString(@"customText", @"6B4A2F");
    skin[@"pattern"] = @(KSRPrefDouble(@"customPattern", 1));
    skin[@"deco"] = @(KSRPrefDouble(@"customDeco", 1));
    _preview.skin = skin;
}
- (void)applyCustom {
    KSRSetPrefValue(@"skinID", @"custom");
    KSRSetPrefValue(@"enabled", @YES);
    UIAlertController *alert = [UIAlertController
        alertControllerWithTitle:@"已应用" message:@"自定义皮肤已生效，打开任意输入框看看。"
        preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"好" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return (NSInteger)_rows.count + 2;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *reuse = @"custom";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:reuse];
    if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1
                                              reuseIdentifier:reuse];
    cell.accessoryView = nil;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    if (indexPath.row < (NSInteger)_rows.count) {
        NSArray<NSString *> *row = _rows[indexPath.row];
        cell.textLabel.text = row[0];
        cell.detailTextLabel.text = [@"#" stringByAppendingString:KSRPrefString(row[1], row[2])];
        UIColorWell *well = [[UIColorWell alloc] initWithFrame:CGRectMake(0, 0, 44, 32)];
        well.selectedColor = KSRColorFromHex(KSRPrefString(row[1], row[2]));
        well.tag = indexPath.row;
        [well addTarget:self action:@selector(colorChanged:)
            forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = well;
    } else if (indexPath.row == (NSInteger)_rows.count) {
        cell.textLabel.text = @"键帽花纹";
        UISegmentedControl *seg = [[UISegmentedControl alloc]
            initWithItems:@[@"纯色", @"交替", @"棋盘", @"横纹"]];
        seg.selectedSegmentIndex = (NSInteger)KSRPrefDouble(@"customPattern", 1);
        [seg addTarget:self action:@selector(patternChanged:)
            forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = seg;
    } else {
        cell.textLabel.text = @"背景图案";
        UISegmentedControl *seg = [[UISegmentedControl alloc]
            initWithItems:@[@"无", @"圆点", @"星星", @"爱心", @"格纹"]];
        seg.selectedSegmentIndex = MIN((NSInteger)KSRPrefDouble(@"customDeco", 1), 4);
        [seg addTarget:self action:@selector(decoChanged:)
            forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = seg;
    }
    return cell;
}
- (void)colorChanged:(UIColorWell *)well {
    NSArray<NSString *> *row = _rows[well.tag];
    KSRSetPrefValue(row[1], KSRHexFromColor(well.selectedColor));
    [self refreshPreview];
    [_table reloadData];
}
- (void)patternChanged:(UISegmentedControl *)seg {
    KSRSetPrefValue(@"customPattern", @(seg.selectedSegmentIndex));
    [self refreshPreview];
}
- (void)decoChanged:(UISegmentedControl *)seg {
    KSRSetPrefValue(@"customDeco", @(seg.selectedSegmentIndex));
    [self refreshPreview];
}
@end

#pragma mark - Root panel

@interface KSRPrefController () <PHPickerViewControllerDelegate>
@end

@implementation KSRPrefController {
    UILabel *_currentSkinLabel;
    KSRPreviewView *_headerPreview;
    UIImageView *_avatarView;
}
- (NSArray *)specifiers {
    if (!_specifiers) {
        _specifiers = [self loadSpecifiersFromPlistName:@"Root" target:self];
    }
    return _specifiers;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.tintColor = [UIColor colorWithRed:0.02 green:0.62 blue:0.47 alpha:1.0];
    CGFloat width = self.table.bounds.size.width;
    if (width < 100) width = [UIScreen mainScreen].bounds.size.width;
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 232)];
    header.autoresizingMask = UIViewAutoresizingFlexibleWidth;

    // Emerald gradient card holding avatar, title and the live preview.
    UIView *card = [[UIView alloc] initWithFrame:CGRectMake(16, 12, width - 32, 208)];
    card.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    card.layer.cornerRadius = 24;
    card.layer.shadowColor = [UIColor colorWithRed:0.0 green:0.45 blue:0.36 alpha:1.0].CGColor;
    card.layer.shadowOpacity = 0.35;
    card.layer.shadowRadius = 16;
    card.layer.shadowOffset = CGSizeMake(0, 8);
    [header addSubview:card];

    CAGradientLayer *gradient = [CAGradientLayer layer];
    gradient.frame = card.bounds;
    gradient.cornerRadius = 24;
    gradient.masksToBounds = YES;
    gradient.colors = @[
        (id)[UIColor colorWithRed:0.05 green:0.72 blue:0.55 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.0 green:0.52 blue:0.44 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.0 green:0.36 blue:0.38 alpha:1.0].CGColor,
    ];
    gradient.startPoint = CGPointMake(0, 0);
    gradient.endPoint = CGPointMake(1, 1);
    [card.layer addSublayer:gradient];

    // Same custom avatar as the Settings entry and the store icon.
    // Tap it to use your own picture instead (long-press to restore).
    _avatarView = [[UIImageView alloc] initWithFrame:CGRectMake(18, 18, 62, 62)];
    _avatarView.layer.cornerRadius = 18;
    _avatarView.layer.masksToBounds = YES;
    _avatarView.layer.borderWidth = 2.5;
    _avatarView.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.9].CGColor;
    _avatarView.contentMode = UIViewContentModeScaleAspectFill;
    _avatarView.userInteractionEnabled = YES;
    [_avatarView addGestureRecognizer:[[UITapGestureRecognizer alloc]
        initWithTarget:self action:@selector(pickAvatar)]];
    [_avatarView addGestureRecognizer:[[UILongPressGestureRecognizer alloc]
        initWithTarget:self action:@selector(resetAvatar)]];
    [card addSubview:_avatarView];
    [self refreshAvatar];

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(94, 22, width - 174, 30)];
    title.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    title.text = @"键盘皮肤替换";
    title.font = [UIFont boldSystemFontOfSize:24];
    title.textColor = [UIColor whiteColor];
    [card addSubview:title];

    UILabel *subtitle = [[UILabel alloc] initWithFrame:CGRectMake(94, 54, width - 174, 20)];
    subtitle.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    subtitle.text = @"作者 Pgg · 系统键盘 + 微信输入法";
    subtitle.font = [UIFont systemFontOfSize:13];
    subtitle.textColor = [UIColor colorWithWhite:1.0 alpha:0.85];
    [card addSubview:subtitle];

    _currentSkinLabel = [[UILabel alloc] initWithFrame:CGRectMake(18, 92, width - 68, 20)];
    _currentSkinLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    _currentSkinLabel.font = [UIFont boldSystemFontOfSize:13];
    _currentSkinLabel.textColor = [UIColor colorWithWhite:1.0 alpha:0.95];
    [card addSubview:_currentSkinLabel];

    _headerPreview = [[KSRPreviewView alloc]
        initWithFrame:CGRectMake(18, 118, width - 68, 72)];
    _headerPreview.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    _headerPreview.layer.cornerRadius = 16;
    _headerPreview.layer.masksToBounds = YES;
    _headerPreview.layer.borderWidth = 1.0;
    _headerPreview.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.35].CGColor;
    [card addSubview:_headerPreview];

    self.table.tableHeaderView = header;
}
- (void)refreshAvatar {
    NSString *b64 = KSRPrefString(@"avatarImage", @"");
    UIImage *image = nil;
    if (b64.length) {
        NSData *data = [[NSData alloc] initWithBase64EncodedString:b64 options:0];
        image = data ? [UIImage imageWithData:data] : nil;
    }
    if (!image) {
        NSString *iconPath = [[NSBundle bundleForClass:[self class]]
            pathForResource:@"icon@3x" ofType:@"png"];
        image = [UIImage imageWithContentsOfFile:iconPath];
    }
    _avatarView.image = image;
}
- (void)pickAvatar {
    PHPickerConfiguration *config = [[PHPickerConfiguration alloc] init];
    config.selectionLimit = 1;
    config.filter = [PHPickerFilter imagesFilter];
    PHPickerViewController *picker = [[PHPickerViewController alloc] initWithConfiguration:config];
    picker.delegate = self;
    [self presentViewController:picker animated:YES completion:nil];
}
- (void)resetAvatar {
    KSRSetPrefValue(@"avatarImage", @"");
    [self refreshAvatar];
}
- (void)picker:(PHPickerViewController *)picker
    didFinishPicking:(NSArray<PHPickerResult *> *)results {
    [picker dismissViewControllerAnimated:YES completion:nil];
    NSItemProvider *provider = results.firstObject.itemProvider;
    if (![provider canLoadObjectOfClass:[UIImage class]]) return;
    __weak typeof(self) weakSelf = self;
    [provider loadObjectOfClass:[UIImage class]
              completionHandler:^(__kindof id<NSItemProviderReading> object, NSError *error) {
        if (![object isKindOfClass:[UIImage class]]) return;
        UIImage *image = (UIImage *)object;
        CGFloat side = MIN(image.size.width, image.size.height);
        CGRect crop = CGRectMake((image.size.width - side) / 2,
                                 (image.size.height - side) / 2, side, side);
        CGImageRef cropped = CGImageCreateWithImageInRect(image.CGImage, crop);
        UIImage *square = [UIImage imageWithCGImage:cropped];
        CGImageRelease(cropped);
        UIGraphicsBeginImageContextWithOptions(CGSizeMake(240, 240), NO, 1.0);
        [square drawInRect:CGRectMake(0, 0, 240, 240)];
        UIImage *small = UIGraphicsGetImageFromCurrentImageContext();
        UIGraphicsEndImageContext();
        NSString *b64 = [UIImagePNGRepresentation(small) base64EncodedStringWithOptions:0];
        dispatch_async(dispatch_get_main_queue(), ^{
            KSRSetPrefValue(@"avatarImage", b64);
            [weakSelf refreshAvatar];
        });
    }];
}
- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self refreshAvatar];
    NSDictionary *skin = KSRCurrentSkin();
    _currentSkinLabel.text = [NSString stringWithFormat:@"当前皮肤：%@（%@）",
                              skin[@"name"], skin[@"category"]];
    _headerPreview.skin = skin;
    [self reloadSpecifiers];
}
@end

#pragma mark - Per-key customization （26键 / 九宫格所有按钮）

// Rows of [identity, defaultLabel, weight]
static NSArray<NSArray<NSArray *> *> *KSRKeyRows(NSString *layout) {
    if ([layout isEqualToString:@"sym"]) {
        NSMutableArray *rows = [NSMutableArray array];
        for (NSString *chars in @[@"1234567890", @"-/:;()¥&@\"", @"。，、？！·…"]) {
            NSMutableArray *row = [NSMutableArray array];
            for (NSUInteger i = 0; i < chars.length; i++) {
                NSString *ch = [chars substringWithRange:NSMakeRange(i, 1)];
                [row addObject:@[ch, ch, @1]];
            }
            [rows addObject:row];
        }
        [rows addObject:@[@[@"abc", @"ABC", @1.4], @[@"globe", @"🌐", @1],
                          @[@"space", @"空格", @4.2], @[@"delete", @"⌫", @1.4],
                          @[@"return", @"发送", @1.8]]];
        return rows;
    }
    if ([layout isEqualToString:@"num"]) {
        return @[
            @[@[@"1", @"1", @1], @[@"2", @"2", @1], @[@"3", @"3", @1]],
            @[@[@"4", @"4", @1], @[@"5", @"5", @1], @[@"6", @"6", @1]],
            @[@[@"7", @"7", @1], @[@"8", @"8", @1], @[@"9", @"9", @1]],
            @[@[@".", @".", @1], @[@"0", @"0", @1], @[@"delete", @"⌫", @1]],
        ];
    }
    if ([layout isEqualToString:@"9"]) {
        return @[
            @[@[@"1", @"1", @1], @[@"2", @"2 ABC", @1], @[@"3", @"3 DEF", @1]],
            @[@[@"4", @"4 GHI", @1], @[@"5", @"5 JKL", @1], @[@"6", @"6 MNO", @1]],
            @[@[@"7", @"7 PQRS", @1], @[@"8", @"8 TUV", @1], @[@"9", @"9 WXYZ", @1]],
            @[@[@"symbols", @"符号", @1], @[@"0", @"0", @1], @[@"delete", @"⌫", @1]],
            @[@[@"clear", @"重输", @1], @[@"abc", @"ABC", @1], @[@"emoji", @"😊", @1]],
            @[@[@"123", @"123", @1], @[@"globe", @"🌐", @1], @[@"space", @"空格", @2.4],
              @[@"return", @"发送", @1.4]],
        ];
    }
    NSMutableArray *rows = [NSMutableArray array];
    for (NSString *letters in @[@"QWERTYUIOP", @"ASDFGHJKL"]) {
        NSMutableArray *row = [NSMutableArray array];
        for (NSUInteger i = 0; i < letters.length; i++) {
            NSString *ch = [letters substringWithRange:NSMakeRange(i, 1)];
            [row addObject:@[ch, ch, @1]];
        }
        [rows addObject:row];
    }
    NSMutableArray *third = [NSMutableArray arrayWithObject:@[@"shift", @"⇧", @1.4]];
    for (NSUInteger i = 0; i < @"ZXCVBNM".length; i++) {
        NSString *ch = [@"ZXCVBNM" substringWithRange:NSMakeRange(i, 1)];
        [third addObject:@[ch, ch, @1]];
    }
    [third addObject:@[@"delete", @"⌫", @1.4]];
    [rows addObject:third];
    [rows addObject:@[@[@"123", @"123", @1.4], @[@"globe", @"🌐", @1],
                      @[@"emoji", @"😊", @1], @[@"space", @"空格", @4.2],
                      @[@"return", @"发送", @1.8]]];
    return rows;
}

@interface KSRKeyEditController : UIViewController <PHPickerViewControllerDelegate>
@property (nonatomic, copy) NSString *layout;
@property (nonatomic, copy) NSString *identity;
@property (nonatomic, copy) NSString *defaultLabel;
@end

@implementation KSRKeyEditController {
    UITextField *_labelField;
    UIColorWell *_bgWell;
    UIColorWell *_textWell;
    UIButton *_previewKey;
    UILabel *_status;
    NSString *_imageBase64;
    UIButton *_imageButton;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = [NSString stringWithFormat:@"自定义按键「%@」", self.defaultLabel];
    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];
    NSDictionary *skin = KSRCurrentSkin();
    NSDictionary *override = KSRKeyOverride(self.layout, self.identity);
    _imageBase64 = override[@"image"];

    _previewKey = [UIButton buttonWithType:UIButtonTypeCustom];
    _previewKey.frame = CGRectMake((self.view.bounds.size.width - 120) / 2, 110, 120, 64);
    _previewKey.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin |
                                   UIViewAutoresizingFlexibleRightMargin;
    _previewKey.layer.cornerRadius = KSRPrefDouble(@"cornerRadius", 8.0);
    _previewKey.titleLabel.font = [UIFont systemFontOfSize:24];
    _previewKey.userInteractionEnabled = NO;
    [self.view addSubview:_previewKey];

    CGFloat y = 210;
    CGFloat width = self.view.bounds.size.width;
    if (width < 100) width = [UIScreen mainScreen].bounds.size.width;
    _labelField = [[UITextField alloc] initWithFrame:CGRectMake(0, 0, 150, 36)];
    _labelField.text = override[@"label"] ?: @"";
    _labelField.placeholder = self.defaultLabel;
    _labelField.textAlignment = NSTextAlignmentRight;
    _labelField.returnKeyType = UIReturnKeyDone;
    UITextField *labelField = _labelField;
    y = [self addRow:@"显示文字" y:y width:width control:^UIView *{ return labelField; }];

    _bgWell = [[UIColorWell alloc] initWithFrame:CGRectMake(0, 0, 52, 36)];
    _bgWell.selectedColor = override[@"bg"] ? KSRColorFromHex(override[@"bg"])
                                            : KSRColorFromHex(skin[@"key"]);
    [_bgWell addTarget:self action:@selector(refreshPreview)
            forControlEvents:UIControlEventValueChanged];
    UIColorWell *bgWell = _bgWell;
    y = [self addRow:@"键帽颜色" y:y width:width control:^UIView *{ return bgWell; }];

    _textWell = [[UIColorWell alloc] initWithFrame:CGRectMake(0, 0, 52, 36)];
    _textWell.selectedColor = override[@"text"] ? KSRColorFromHex(override[@"text"])
                                                : KSRColorFromHex(skin[@"text"]);
    [_textWell addTarget:self action:@selector(refreshPreview)
              forControlEvents:UIControlEventValueChanged];
    UIColorWell *textWell = _textWell;
    y = [self addRow:@"文字颜色" y:y width:width control:^UIView *{ return textWell; }];
    [_labelField addTarget:self action:@selector(refreshPreview)
          forControlEvents:UIControlEventEditingChanged];

    _imageButton = [self actionButton:_imageBase64.length ? @"更换按键图片" : @"给这个按键添加图片"
                                color:[UIColor systemPinkColor] y:y + 16 width:width];
    [_imageButton addTarget:self action:@selector(pickImage)
           forControlEvents:UIControlEventTouchUpInside];
    UIButton *save = [self actionButton:@"保存这个按键" color:[UIColor systemBlueColor]
                                      y:y + 82 width:width];
    [save addTarget:self action:@selector(save) forControlEvents:UIControlEventTouchUpInside];
    UIButton *reset = [self actionButton:@"恢复默认（去掉图片）" color:[UIColor systemGrayColor]
                                       y:y + 148 width:width];
    [reset addTarget:self action:@selector(reset) forControlEvents:UIControlEventTouchUpInside];

    _status = [[UILabel alloc] initWithFrame:CGRectMake(20, y + 214, width - 40, 24)];
    _status.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    _status.textAlignment = NSTextAlignmentCenter;
    _status.font = [UIFont systemFontOfSize:14];
    _status.textColor = [UIColor systemGreenColor];
    [self.view addSubview:_status];
    [self refreshPreview];
}
- (CGFloat)addRow:(NSString *)title y:(CGFloat)y width:(CGFloat)width
          control:(UIView *(^)(void))makeControl {
    UIView *row = [[UIView alloc] initWithFrame:CGRectMake(20, y, width - 40, 56)];
    row.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    row.backgroundColor = [UIColor secondarySystemGroupedBackgroundColor];
    row.layer.cornerRadius = 12;
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(16, 14, 120, 28)];
    label.text = title;
    label.font = [UIFont systemFontOfSize:16];
    [row addSubview:label];
    UIView *control = makeControl();
    control.frame = CGRectMake(row.bounds.size.width - control.bounds.size.width - 16,
                               (56 - control.bounds.size.height) / 2,
                               control.bounds.size.width, control.bounds.size.height);
    control.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    [row addSubview:control];
    [self.view addSubview:row];
    return y + 68;
}
- (UIButton *)actionButton:(NSString *)title color:(UIColor *)color
                         y:(CGFloat)y width:(CGFloat)width {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    button.frame = CGRectMake(24, y, width - 48, 50);
    button.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [button setTitle:title forState:UIControlStateNormal];
    button.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    [button setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    button.backgroundColor = color;
    button.layer.cornerRadius = 12;
    [self.view addSubview:button];
    return button;
}
- (void)refreshPreview {
    _previewKey.backgroundColor = _bgWell.selectedColor;
    [_previewKey setTitleColor:_textWell.selectedColor forState:UIControlStateNormal];
    UIImage *image = nil;
    if (_imageBase64.length) {
        NSData *data = [[NSData alloc] initWithBase64EncodedString:_imageBase64 options:0];
        image = data ? [UIImage imageWithData:data] : nil;
    }
    [_previewKey setBackgroundImage:image forState:UIControlStateNormal];
    _previewKey.clipsToBounds = YES;
    [_previewKey setTitle:_labelField.text.length ? _labelField.text : self.defaultLabel
                 forState:UIControlStateNormal];
    [_imageButton setTitle:_imageBase64.length ? @"更换按键图片" : @"给这个按键添加图片"
                  forState:UIControlStateNormal];
}
- (void)pickImage {
    PHPickerConfiguration *config = [[PHPickerConfiguration alloc] init];
    config.selectionLimit = 1;
    config.filter = [PHPickerFilter imagesFilter];
    PHPickerViewController *picker = [[PHPickerViewController alloc] initWithConfiguration:config];
    picker.delegate = self;
    [self presentViewController:picker animated:YES completion:nil];
}
- (void)picker:(PHPickerViewController *)picker
    didFinishPicking:(NSArray<PHPickerResult *> *)results {
    [picker dismissViewControllerAnimated:YES completion:nil];
    NSItemProvider *provider = results.firstObject.itemProvider;
    if (![provider canLoadObjectOfClass:[UIImage class]]) return;
    __weak typeof(self) weakSelf = self;
    [provider loadObjectOfClass:[UIImage class]
              completionHandler:^(__kindof id<NSItemProviderReading> object, NSError *error) {
        if (![object isKindOfClass:[UIImage class]]) return;
        UIImage *image = (UIImage *)object;
        // Downscale before storing so the preferences stay small.
        CGFloat maxSide = 200.0;
        CGFloat scale = MIN(1.0, maxSide / MAX(image.size.width, image.size.height));
        CGSize size = CGSizeMake(image.size.width * scale, image.size.height * scale);
        UIGraphicsBeginImageContextWithOptions(size, NO, 1.0);
        [image drawInRect:CGRectMake(0, 0, size.width, size.height)];
        UIImage *small = UIGraphicsGetImageFromCurrentImageContext();
        UIGraphicsEndImageContext();
        NSData *png = UIImagePNGRepresentation(small);
        NSString *b64 = [png base64EncodedStringWithOptions:0];
        dispatch_async(dispatch_get_main_queue(), ^{
            __strong typeof(weakSelf) strongSelf = weakSelf;
            if (!strongSelf) return;
            strongSelf->_imageBase64 = b64;
            [strongSelf refreshPreview];
            strongSelf->_status.text = @"图片已选好，点「保存这个按键」生效";
        });
    }];
}
- (void)save {
    NSMutableDictionary *override = [NSMutableDictionary dictionary];
    override[@"bg"] = KSRHexFromColor(_bgWell.selectedColor);
    override[@"text"] = KSRHexFromColor(_textWell.selectedColor);
    if (_labelField.text.length) override[@"label"] = _labelField.text;
    if (_imageBase64.length) override[@"image"] = _imageBase64;
    KSRSetKeyOverride(self.layout, self.identity, override);
    _status.text = @"✓ 已保存，键盘上立即生效";
}
- (void)reset {
    KSRSetKeyOverride(self.layout, self.identity, nil);
    _labelField.text = @"";
    _imageBase64 = nil;
    NSDictionary *skin = KSRCurrentSkin();
    _bgWell.selectedColor = KSRColorFromHex(skin[@"key"]);
    _textWell.selectedColor = KSRColorFromHex(skin[@"text"]);
    [self refreshPreview];
    _status.text = @"✓ 已恢复默认";
}
@end

@interface KSRKeyGridController : UIViewController
@property (nonatomic, copy) NSString *layout;
@end

@implementation KSRKeyGridController {
    UIScrollView *_scroll;
    BOOL _mergeMode;
    NSMutableOrderedSet<NSString *> *_selected;
    NSMutableDictionary<NSString *, NSString *> *_selectedLabels;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = [self.layout isEqualToString:@"9"] ? @"九宫格按钮自定义"
               : [self.layout isEqualToString:@"num"] ? @"数字键盘按钮自定义"
               : [self.layout isEqualToString:@"sym"] ? @"符号26键按钮自定义"
               : @"26键按钮自定义";
    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc]
        initWithTitle:@"全部恢复" style:UIBarButtonItemStylePlain
               target:self action:@selector(resetAll)];
    _scroll = [[UIScrollView alloc] initWithFrame:self.view.bounds];
    _scroll.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:_scroll];
}
- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self rebuild];
}
- (void)resetAll {
    UIAlertController *alert = [UIAlertController
        alertControllerWithTitle:@"全部恢复默认？"
        message:@"这个布局所有按键的自定义颜色和文字都会清除。"
        preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"取消"
        style:UIAlertActionStyleCancel handler:nil]];
    __weak typeof(self) weakSelf = self;
    [alert addAction:[UIAlertAction actionWithTitle:@"恢复"
        style:UIAlertActionStyleDestructive handler:^(__unused UIAlertAction *action) {
            KSRClearAllKeyOverrides(weakSelf.layout);
            [weakSelf rebuild];
        }]];
    [self presentViewController:alert animated:YES completion:nil];
}
- (void)rebuild {
    for (UIView *sub in [_scroll.subviews copy]) [sub removeFromSuperview];
    NSDictionary *skin = KSRCurrentSkin();
    CGFloat width = self.view.bounds.size.width;
    if (width < 100) width = [UIScreen mainScreen].bounds.size.width;
    UILabel *hint = [[UILabel alloc] initWithFrame:CGRectMake(20, 14, width - 40, 44)];
    hint.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    hint.numberOfLines = 2;
    hint.font = [UIFont systemFontOfSize:14];
    hint.textColor = [UIColor secondaryLabelColor];
    hint.text = _mergeMode
        ? @"连键模式：点选多个按键，横排、竖排都可以连（九宫格左右竖排也能连），再点「保存连键」，它们会连成一个大按键。已连的按键带绿色边框。"
        : @"点任意按键，单独改颜色、文字或加图片。想把多个按键连成一个大按键，点下面「连键合并」。";
    [_scroll addSubview:hint];

    UIView *board = [[UIView alloc] initWithFrame:CGRectMake(14, 66, width - 28, 10)];
    board.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    board.backgroundColor = KSRColorFromHex(skin[@"bg"]);
    board.layer.cornerRadius = 16;
    [_scroll addSubview:board];

    NSArray *rows = KSRKeyRows(self.layout);
    CGFloat pad = 8, gap = 5;
    CGFloat boardWidth = width - 28;
    CGFloat rowH = ([self.layout isEqualToString:@"26"] ||
                    [self.layout isEqualToString:@"sym"]) ? 52 : 58;
    CGFloat y = pad;
    for (NSArray *row in rows) {
        double total = 0;
        for (NSArray *key in row) total += [key[2] doubleValue];
        CGFloat unit = (boardWidth - pad * 2 - gap * (row.count - 1)) / total;
        CGFloat x = pad;
        if (row.count == 9) x += unit * 0.5;
        for (NSArray *key in row) {
            NSString *identity = key[0];
            NSString *label = key[1];
            CGFloat w = unit * [key[2] doubleValue];
            NSDictionary *override = KSRKeyOverride(self.layout, identity);
            BOOL special = [@[@"shift", @"delete", @"123", @"globe", @"emoji", @"symbols", @"clear", @"abc"]
                            containsObject:identity];
            BOOL accent = [identity isEqualToString:@"return"];
            UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
            button.frame = CGRectMake(x, y, w, rowH);
            button.backgroundColor = override[@"bg"] ? KSRColorFromHex(override[@"bg"])
                : (accent ? KSRColorFromHex(skin[@"accent"])
                          : (special ? KSRColorFromHex(skin[@"alt"])
                                     : KSRColorFromHex(skin[@"key"])));
            button.layer.cornerRadius = KSRPrefDouble(@"cornerRadius", 8.0);
            NSString *b64 = override[@"image"];
            UIImage *keyImage = nil;
            if ([b64 isKindOfClass:[NSString class]] && b64.length) {
                NSData *data = [[NSData alloc] initWithBase64EncodedString:b64 options:0];
                keyImage = data ? [UIImage imageWithData:data] : nil;
            }
            [button setBackgroundImage:keyImage forState:UIControlStateNormal];
            button.clipsToBounds = YES;
            [button setTitle:[override[@"label"] length] ? override[@"label"] : label
                    forState:UIControlStateNormal];
            [button setTitleColor:override[@"text"] ? KSRColorFromHex(override[@"text"])
                : (accent ? [UIColor whiteColor] : KSRColorFromHex(skin[@"text"]))
                         forState:UIControlStateNormal];
            button.titleLabel.font = [UIFont systemFontOfSize:label.length > 2 ? 13 : 18];
            button.titleLabel.adjustsFontSizeToFitWidth = YES;
            BOOL inMerged = NO;
            for (NSDictionary *group in KSRMergedGroups(self.layout)) {
                if ([group[@"keys"] containsObject:identity]) inMerged = YES;
            }
            if ([_selected containsObject:identity]) {
                button.layer.borderWidth = 3.0;
                button.layer.borderColor = [UIColor systemOrangeColor].CGColor;
            } else if (inMerged) {
                button.layer.borderWidth = 2.5;
                button.layer.borderColor =
                    [UIColor colorWithRed:0.02 green:0.62 blue:0.47 alpha:1.0].CGColor;
            }
            button.accessibilityIdentifier = identity;
            button.accessibilityLabel = label;
            [button addTarget:self action:@selector(keyTapped:)
             forControlEvents:UIControlEventTouchUpInside];
            if (override) {
                UIView *dot = [[UIView alloc] initWithFrame:CGRectMake(w - 12, 5, 7, 7)];
                dot.backgroundColor = [UIColor systemOrangeColor];
                dot.layer.cornerRadius = 3.5;
                dot.userInteractionEnabled = NO;
                [button addSubview:dot];
            }
            [board addSubview:button];
            x += w + gap;
        }
        y += rowH + gap + 3;
    }
    board.frame = CGRectMake(14, 66, boardWidth, y + pad);
    CGFloat below = 66 + y + pad + 16;

    UIButton *mergeButton = [UIButton buttonWithType:UIButtonTypeSystem];
    mergeButton.frame = CGRectMake(14, below, (width - 40) / 2, 50);
    mergeButton.backgroundColor = _mergeMode
        ? [UIColor systemOrangeColor]
        : [UIColor colorWithRed:0.02 green:0.62 blue:0.47 alpha:1.0];
    mergeButton.layer.cornerRadius = 14;
    [mergeButton setTitle:_mergeMode ? @"取消连键" : @"🔗 连键合并"
                 forState:UIControlStateNormal];
    [mergeButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    mergeButton.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    [mergeButton addTarget:self action:@selector(toggleMergeMode)
          forControlEvents:UIControlEventTouchUpInside];
    [_scroll addSubview:mergeButton];

    UIButton *saveButton = [UIButton buttonWithType:UIButtonTypeSystem];
    saveButton.frame = CGRectMake(26 + (width - 40) / 2, below, (width - 40) / 2, 50);
    saveButton.backgroundColor = [UIColor secondarySystemGroupedBackgroundColor];
    saveButton.layer.cornerRadius = 14;
    [saveButton setTitle:[NSString stringWithFormat:@"保存连键（已选 %lu）",
                          (unsigned long)_selected.count]
                forState:UIControlStateNormal];
    saveButton.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    saveButton.enabled = _mergeMode && _selected.count >= 2;
    [saveButton addTarget:self action:@selector(saveMergedGroup)
         forControlEvents:UIControlEventTouchUpInside];
    [_scroll addSubview:saveButton];
    below += 66;

    NSArray *groups = KSRMergedGroups(self.layout);
    for (NSUInteger i = 0; i < groups.count; i++) {
        NSDictionary *group = groups[i];
        UILabel *row = [[UILabel alloc] initWithFrame:CGRectMake(20, below, width - 110, 40)];
        row.font = [UIFont systemFontOfSize:15];
        row.text = [NSString stringWithFormat:@"🔗 %@",
                    [group[@"label"] length] ? group[@"label"]
                        : [group[@"keys"] componentsJoinedByString:@" + "]];
        [_scroll addSubview:row];
        UIButton *del = [UIButton buttonWithType:UIButtonTypeSystem];
        del.frame = CGRectMake(width - 84, below, 64, 40);
        del.tag = (NSInteger)i;
        [del setTitle:@"解除" forState:UIControlStateNormal];
        [del setTitleColor:[UIColor systemRedColor] forState:UIControlStateNormal];
        [del addTarget:self action:@selector(deleteMergedGroup:)
      forControlEvents:UIControlEventTouchUpInside];
        [_scroll addSubview:del];
        below += 44;
    }
    _scroll.contentSize = CGSizeMake(width, below + 40);
}
- (void)toggleMergeMode {
    _mergeMode = !_mergeMode;
    if (!_selected) {
        _selected = [NSMutableOrderedSet orderedSet];
        _selectedLabels = [NSMutableDictionary dictionary];
    }
    if (!_mergeMode) {
        [_selected removeAllObjects];
        [_selectedLabels removeAllObjects];
    }
    [self rebuild];
}
- (void)saveMergedGroup {
    if (_selected.count < 2) return;
    UIAlertController *alert = [UIAlertController
        alertControllerWithTitle:@"连起来的按键带边框吗？"
        message:@"每个字母仍留在自己原来的位置，只是键帽连成一整块。"
        preferredStyle:UIAlertControllerStyleAlert];
    __weak typeof(self) weakSelf = self;
    for (NSNumber *border in @[@YES, @NO]) {
        [alert addAction:[UIAlertAction
            actionWithTitle:border.boolValue ? @"带边框" : @"不带边框"
            style:UIAlertActionStyleDefault
            handler:^(__unused UIAlertAction *action) {
                __strong typeof(weakSelf) strongSelf = weakSelf;
                if (!strongSelf) return;
                if (border.boolValue) {
                    [strongSelf pickBorderColor];
                } else {
                    [strongSelf finishSaveMergedGroupWithBorder:NO color:nil];
                }
            }]];
    }
    [alert addAction:[UIAlertAction actionWithTitle:@"取消"
        style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}
- (void)finishSaveMergedGroupWithBorder:(BOOL)border color:(UIColor *)color {
    NSMutableArray *groups = [KSRMergedGroups(self.layout) mutableCopy];
    NSMutableArray *labels = [NSMutableArray array];
    for (NSString *identity in _selected) {
        [labels addObject:_selectedLabels[identity] ?: identity];
    }
    NSMutableDictionary *group = [@{@"keys": [_selected array],
                                    @"label": [labels componentsJoinedByString:@" "],
                                    @"border": @(border)} mutableCopy];
    if (border && color) group[@"borderColor"] = KSRHexFromColor(color);
    [groups addObject:group];
    KSRSetMergedGroups(self.layout, groups);
    _mergeMode = NO;
    [_selected removeAllObjects];
    [_selectedLabels removeAllObjects];
    [self rebuild];
}
- (void)pickBorderColor {
    UIViewController *page = [[UIViewController alloc] init];
    page.title = @"边框颜色";
    page.view.backgroundColor = [UIColor systemGroupedBackgroundColor];
    UILabel *hint = [[UILabel alloc] initWithFrame:CGRectMake(20, 110, 340, 60)];
    hint.numberOfLines = 2;
    hint.text = @"点下面色块选连键边框的颜色，选好点右上角保存。";
    hint.textColor = [UIColor secondaryLabelColor];
    [page.view addSubview:hint];
    UIColorWell *well = [[UIColorWell alloc] initWithFrame:CGRectMake(20, 190, 120, 60)];
    well.selectedColor = KSRColorFromHex(KSRCurrentSkin()[@"accent"]);
    well.supportsAlpha = NO;
    [page.view addSubview:well];
    objc_setAssociatedObject(page, @selector(pickBorderColor), well,
                             OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    page.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc]
        initWithTitle:@"保存" style:UIBarButtonItemStyleDone
        target:self action:@selector(saveBorderColor)];
    [self.navigationController pushViewController:page animated:YES];
}
- (void)saveBorderColor {
    UIViewController *page = self.navigationController.topViewController;
    UIColorWell *well = objc_getAssociatedObject(page, @selector(pickBorderColor));
    [self finishSaveMergedGroupWithBorder:YES color:well.selectedColor];
    [self.navigationController popViewControllerAnimated:YES];
}
- (void)deleteMergedGroup:(UIButton *)sender {
    NSMutableArray *groups = [KSRMergedGroups(self.layout) mutableCopy];
    if (sender.tag < (NSInteger)groups.count) {
        [groups removeObjectAtIndex:(NSUInteger)sender.tag];
        KSRSetMergedGroups(self.layout, groups);
    }
    [self rebuild];
}
- (void)keyTapped:(UIButton *)sender {
    if (_mergeMode) {
        NSString *identity = sender.accessibilityIdentifier;
        if ([_selected containsObject:identity]) {
            [_selected removeObject:identity];
            [_selectedLabels removeObjectForKey:identity];
        } else {
            [_selected addObject:identity];
            _selectedLabels[identity] = sender.accessibilityLabel ?: identity;
        }
        [self rebuild];
        return;
    }
    KSRKeyEditController *editor = [[KSRKeyEditController alloc] init];
    editor.layout = self.layout;
    editor.identity = sender.accessibilityIdentifier;
    editor.defaultLabel = sender.accessibilityLabel;
    [self.navigationController pushViewController:editor animated:YES];
}
@end

@implementation KSRKeyCustom26Controller
- (void)viewDidLoad {
    KSRKeyGridController *grid = [[KSRKeyGridController alloc] init];
    grid.layout = @"26";
    [self addChildViewController:grid];
    grid.view.frame = self.view.bounds;
    grid.view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:grid.view];
    [grid didMoveToParentViewController:self];
    self.title = grid.title;
    self.navigationItem.rightBarButtonItem = grid.navigationItem.rightBarButtonItem;
}
@end

@implementation KSRKeyCustom9Controller
- (void)viewDidLoad {
    KSRKeyGridController *grid = [[KSRKeyGridController alloc] init];
    grid.layout = @"9";
    [self addChildViewController:grid];
    grid.view.frame = self.view.bounds;
    grid.view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:grid.view];
    [grid didMoveToParentViewController:self];
    self.title = grid.title;
    self.navigationItem.rightBarButtonItem = grid.navigationItem.rightBarButtonItem;
}
@end
@implementation KSRKeyCustomNumController
- (void)viewDidLoad {
    KSRKeyGridController *grid = [[KSRKeyGridController alloc] init];
    grid.layout = @"num";
    [self addChildViewController:grid];
    grid.view.frame = self.view.bounds;
    grid.view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:grid.view];
    [grid didMoveToParentViewController:self];
    self.title = grid.title;
    self.navigationItem.rightBarButtonItem = grid.navigationItem.rightBarButtonItem;
}
@end
@implementation KSRKeyCustomSymController
- (void)viewDidLoad {
    KSRKeyGridController *grid = [[KSRKeyGridController alloc] init];
    grid.layout = @"sym";
    [self addChildViewController:grid];
    grid.view.frame = self.view.bounds;
    grid.view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:grid.view];
    [grid didMoveToParentViewController:self];
    self.title = grid.title;
    self.navigationItem.rightBarButtonItem = grid.navigationItem.rightBarButtonItem;
}
@end


@interface KSRBgColorController () <UIImagePickerControllerDelegate, UINavigationControllerDelegate>
@end
@implementation KSRBgColorController {
    UIColorWell *_well;
    UILabel *_status;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"键盘背景颜色/图片";
    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];
    UILabel *hint = [[UILabel alloc] initWithFrame:CGRectMake(20, 110, 350, 70)];
    hint.numberOfLines = 3;
    hint.text = @"选整个键盘的背景色，或添加一张背景图片铺满整个键盘。保存后自动打开「键盘背景跟随皮肤」；点清除则回到皮肤背景。";
    hint.textColor = [UIColor secondaryLabelColor];
    [self.view addSubview:hint];
    _well = [[UIColorWell alloc] initWithFrame:CGRectMake(20, 200, 140, 64)];
    NSString *hex = KSRPrefString(@"customBgColor", @"");
    _well.selectedColor = hex.length ? KSRColorFromHex(hex)
                                     : KSRColorFromHex(KSRCurrentSkin()[@"bg"]);
    _well.supportsAlpha = NO;
    [self.view addSubview:_well];
    _status = [[UILabel alloc] initWithFrame:CGRectMake(20, 290, 350, 30)];
    _status.textColor = [UIColor secondaryLabelColor];
    [self.view addSubview:_status];
    UIButton *save = [UIButton buttonWithType:UIButtonTypeSystem];
    save.frame = CGRectMake(20, 340, 350, 54);
    save.backgroundColor = [UIColor colorWithRed:0.02 green:0.62 blue:0.47 alpha:1.0];
    save.layer.cornerRadius = 14;
    [save setTitle:@"保存背景色" forState:UIControlStateNormal];
    [save setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    save.titleLabel.font = [UIFont boldSystemFontOfSize:17];
    [save addTarget:self action:@selector(saveColor) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:save];
    UIButton *pick = [UIButton buttonWithType:UIButtonTypeSystem];
    pick.frame = CGRectMake(20, 410, 350, 54);
    pick.backgroundColor = [UIColor secondarySystemGroupedBackgroundColor];
    pick.layer.cornerRadius = 14;
    [pick setTitle:@"🖼 添加背景图片" forState:UIControlStateNormal];
    [pick addTarget:self action:@selector(pickImage) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:pick];
    UIButton *clear = [UIButton buttonWithType:UIButtonTypeSystem];
    clear.frame = CGRectMake(20, 480, 350, 54);
    clear.backgroundColor = [UIColor secondarySystemGroupedBackgroundColor];
    clear.layer.cornerRadius = 14;
    [clear setTitle:@"清除自定义颜色和图片（用皮肤背景）" forState:UIControlStateNormal];
    [clear addTarget:self action:@selector(clearColor) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:clear];
}
- (void)saveColor {
    KSRSetPrefValue(@"customBgColor", KSRHexFromColor(_well.selectedColor));
    KSRSetPrefValue(@"bgFollowSkin", @YES);
    _status.text = @"✓ 已保存，键盘背景立即变色";
}
- (void)clearColor {
    KSRSetPrefValue(@"customBgColor", @"");
    KSRSetPrefValue(@"customBgImage", @"");
    _status.text = @"✓ 已清除，回到皮肤背景";
}
- (void)pickImage {
    UIImagePickerController *picker = [[UIImagePickerController alloc] init];
    picker.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
    picker.delegate = self;
    [self presentViewController:picker animated:YES completion:nil];
}
- (void)imagePickerController:(UIImagePickerController *)picker
    didFinishPickingMediaWithInfo:(NSDictionary<UIImagePickerControllerInfoKey, id> *)info {
    [picker dismissViewControllerAnimated:YES completion:nil];
    UIImage *image = info[UIImagePickerControllerOriginalImage];
    if (!image) return;
    // Downscale to keep prefs small.
    CGFloat maxSide = 900;
    CGFloat scale = MIN(1.0, maxSide / MAX(image.size.width, image.size.height));
    CGSize size = CGSizeMake(image.size.width * scale, image.size.height * scale);
    UIGraphicsBeginImageContextWithOptions(size, NO, 1.0);
    [image drawInRect:CGRectMake(0, 0, size.width, size.height)];
    UIImage *small = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    NSData *jpeg = UIImageJPEGRepresentation(small ?: image, 0.8);
    if (!jpeg) return;
    KSRSetPrefValue(@"customBgImage", [jpeg base64EncodedStringWithOptions:0]);
    KSRSetPrefValue(@"bgFollowSkin", @YES);
    _status.text = @"✓ 背景图片已保存，整个键盘背景换成这张图";
}
@end

#pragma mark - Import skin packages (.zip)

#import <zlib.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

// Minimal ZIP reader (stored + deflate) so skin packages can be imported
// without third-party libraries. Returns filename -> NSData.
static NSDictionary<NSString *, NSData *> *KSRUnzip(NSData *zip) {
    const uint8_t *bytes = zip.bytes;
    NSUInteger len = zip.length;
    if (len < 22) return nil;
    // Find End Of Central Directory record.
    NSInteger eocd = -1;
    for (NSInteger i = (NSInteger)len - 22; i >= 0 && i >= (NSInteger)len - 66000; i--) {
        if (bytes[i] == 0x50 && bytes[i + 1] == 0x4B && bytes[i + 2] == 0x05 && bytes[i + 3] == 0x06) {
            eocd = i;
            break;
        }
    }
    if (eocd < 0) return nil;
    uint16_t (^u16)(NSUInteger) = ^uint16_t(NSUInteger off) {
        return (uint16_t)(bytes[off] | (bytes[off + 1] << 8));
    };
    uint32_t (^u32)(NSUInteger) = ^uint32_t(NSUInteger off) {
        return (uint32_t)bytes[off] | ((uint32_t)bytes[off + 1] << 8) |
               ((uint32_t)bytes[off + 2] << 16) | ((uint32_t)bytes[off + 3] << 24);
    };
    NSUInteger cdOffset = u32(eocd + 16);
    NSUInteger count = u16(eocd + 10);
    NSMutableDictionary *files = [NSMutableDictionary dictionary];
    NSUInteger pos = cdOffset;
    for (NSUInteger n = 0; n < count && pos + 46 <= len; n++) {
        if (!(bytes[pos] == 0x50 && bytes[pos + 1] == 0x4B &&
              bytes[pos + 2] == 0x01 && bytes[pos + 3] == 0x02)) break;
        uint16_t method = u16(pos + 10);
        uint32_t compSize = u32(pos + 20);
        uint32_t rawSize = u32(pos + 24);
        uint16_t nameLen = u16(pos + 28);
        uint16_t extraLen = u16(pos + 30);
        uint16_t commentLen = u16(pos + 32);
        uint32_t localOffset = u32(pos + 42);
        NSString *name = [[NSString alloc] initWithBytes:bytes + pos + 46
                                                  length:nameLen
                                                encoding:NSUTF8StringEncoding];
        pos += 46 + nameLen + extraLen + commentLen;
        if (!name.length || [name hasSuffix:@"/"] || rawSize > 32 * 1024 * 1024) continue;
        if (localOffset + 30 > len) continue;
        uint16_t lNameLen = u16(localOffset + 26);
        uint16_t lExtraLen = u16(localOffset + 28);
        NSUInteger dataStart = localOffset + 30 + lNameLen + lExtraLen;
        if (dataStart + compSize > len) continue;
        NSData *comp = [NSData dataWithBytes:bytes + dataStart length:compSize];
        NSData *raw = nil;
        if (method == 0) {
            raw = comp;
        } else if (method == 8) {
            NSMutableData *out = [NSMutableData dataWithLength:rawSize];
            z_stream stream = {0};
            stream.next_in = (Bytef *)comp.bytes;
            stream.avail_in = (uInt)comp.length;
            stream.next_out = out.mutableBytes;
            stream.avail_out = (uInt)rawSize;
            if (inflateInit2(&stream, -15) == Z_OK) {
                if (inflate(&stream, Z_FINISH) == Z_STREAM_END ||
                    stream.total_out == rawSize) {
                    raw = out;
                }
                inflateEnd(&stream);
            }
        }
        if (raw) files[name] = raw;
    }
    return files.count ? files : nil;
}

static NSString *KSRImportIdentity(NSString *base) {
    NSString *n = [[base lowercaseString] stringByTrimmingCharactersInSet:
        [NSCharacterSet whitespaceCharacterSet]];
    for (NSString *suffix in @[@"@3x", @"@2x", @"@1x"]) {
        if ([n hasSuffix:suffix]) n = [n substringToIndex:n.length - suffix.length];
    }
    NSDictionary *aliases = @{@"delete": @"delete", @"backspace": @"delete", @"del": @"delete",
        @"shift": @"shift", @"caps": @"shift", @"space": @"space", @"spacebar": @"space",
        @"return": @"return", @"enter": @"return", @"send": @"return",
        @"globe": @"globe", @"emoji": @"emoji", @"symbols": @"symbols",
        @"symbol": @"symbols", @"123": @"123", @"abc": @"abc",
        @"空格": @"space", @"发送": @"return", @"删除": @"delete", @"符号": @"symbols",
        // WeChat input method skin package naming, same as built-in 蓝色大肥鱼.
        @"删除键": @"delete", @"发送键": @"return", @"大小写": @"shift",
        @"符号键": @"symbols", @"表情": @"emoji", @"表情键": @"emoji",
        @"中英文": @"globe", @"中英文按键": @"globe", @"眼睛空格": @"space",
        @"1空格": @"space", @"1删除": @"delete", @"1发送": @"return",
        @"1大小写": @"shift", @"1符号": @"symbols", @"1表情": @"emoji",
        @"1中英文": @"globe", @"1中英文按键": @"globe", @"1数字": @"123",
        @"数字": @"123", @"001": @"space"};
    if (aliases[n]) return aliases[n];
    if (n.length == 1) return [n uppercaseString];
    return nil;
}

static NSString *KSRDownscaledBase64(NSData *data, CGFloat maxSide) {
    UIImage *image = [UIImage imageWithData:data];
    if (!image) return nil;
    CGFloat scale = MIN(1.0, maxSide / MAX(image.size.width, image.size.height));
    CGSize size = CGSizeMake(MAX(1, image.size.width * scale),
                             MAX(1, image.size.height * scale));
    UIGraphicsBeginImageContextWithOptions(size, NO, 1.0);
    [image drawInRect:CGRectMake(0, 0, size.width, size.height)];
    UIImage *small = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    NSData *jpeg = UIImageJPEGRepresentation(small, 0.82);
    return [jpeg base64EncodedStringWithOptions:0];
}

@interface KSRImportController () <UITableViewDataSource, UITableViewDelegate,
                                     UIDocumentPickerDelegate>
@end

@implementation KSRImportController {
    UITableView *_table;
    UISegmentedControl *_targetSeg;
    UILabel *_status;
}
- (NSArray<NSDictionary *> *)importedSkins {
    NSArray *skins = KSRPrefValue(@"importedSkins");
    return [skins isKindOfClass:[NSArray class]] ? skins : @[];
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"导入皮肤压缩包";
    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];

    CGFloat width = self.view.bounds.size.width;
    if (width < 100) width = [UIScreen mainScreen].bounds.size.width;
    UILabel *hint = [[UILabel alloc] initWithFrame:CGRectMake(20, 100, width - 40, 110)];
    hint.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    hint.numberOfLines = 0;
    hint.font = [UIFont systemFontOfSize:14];
    hint.textColor = [UIColor secondaryLabelColor];
    hint.text = @"导入 .zip 皮肤包，系统键盘和微信输入法都能用。\n\n"
        @"支持微信输入法皮肤包（style.ini + 空格/删除键/大小写/发送键等命名图片），和内置主题一样导入。\n包里也可以放：skin.json（名称和配色）、background.png（键盘背景图）、"
        @"以及按按键命名的图片（Q.png、A.png、2.png、space.png、delete.png、发送.png…），"
        @"放进 26/ 或 9/ 文件夹就只作用于对应布局。没有 skin.json 也能导入，"
        @"会用压缩包文件名作皮肤名。";
    [self.view addSubview:hint];

    _targetSeg = [[UISegmentedControl alloc]
        initWithItems:@[@"两个都用", @"只系统键盘", @"只微信输入法"]];
    _targetSeg.selectedSegmentIndex = 0;
    _targetSeg.frame = CGRectMake(20, 222, width - 40, 36);
    _targetSeg.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [self.view addSubview:_targetSeg];

    UIButton *importButton = [UIButton buttonWithType:UIButtonTypeSystem];
    importButton.frame = CGRectMake(24, 272, width - 48, 52);
    importButton.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [importButton setTitle:@"选择皮肤压缩包导入" forState:UIControlStateNormal];
    importButton.titleLabel.font = [UIFont boldSystemFontOfSize:17];
    [importButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    importButton.backgroundColor = [UIColor systemPinkColor];
    importButton.layer.cornerRadius = 12;
    [importButton addTarget:self action:@selector(pickPackage)
           forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:importButton];

    _status = [[UILabel alloc] initWithFrame:CGRectMake(20, 332, width - 40, 44)];
    _status.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    _status.numberOfLines = 2;
    _status.textAlignment = NSTextAlignmentCenter;
    _status.font = [UIFont systemFontOfSize:14];
    _status.textColor = [UIColor secondaryLabelColor];
    [self.view addSubview:_status];

    _table = [[UITableView alloc] initWithFrame:CGRectMake(0, 384, width,
        self.view.bounds.size.height - 384) style:UITableViewStyleInsetGrouped];
    _table.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _table.dataSource = self;
    _table.delegate = self;
    [self.view addSubview:_table];
}
- (void)pickPackage {
    UTType *zipType = [UTType typeWithIdentifier:@"public.zip-archive"];
    UIDocumentPickerViewController *picker = [[UIDocumentPickerViewController alloc]
        initForOpeningContentTypes:zipType ? @[zipType] : @[UTTypeData]];
    picker.delegate = self;
    picker.allowsMultipleSelection = NO;
    [self presentViewController:picker animated:YES completion:nil];
}
- (void)documentPicker:(UIDocumentPickerViewController *)controller
    didPickDocumentsAtURLs:(NSArray<NSURL *> *)urls {
    NSURL *url = urls.firstObject;
    if (!url) return;
    BOOL scoped = [url startAccessingSecurityScopedResource];
    NSData *data = [NSData dataWithContentsOfURL:url];
    if (scoped) [url stopAccessingSecurityScopedResource];
    if (!data.length) {
        _status.text = @"读不到这个文件，换个压缩包试试。";
        return;
    }
    NSDictionary<NSString *, NSData *> *files = KSRUnzip(data);
    if (!files.count) {
        _status.text = @"这个压缩包解不开，请确认是 .zip 格式。";
        return;
    }
    NSString *fallbackName = [[url.lastPathComponent stringByDeletingPathExtension]
        stringByReplacingOccurrencesOfString:@"_" withString:@" "];
    NSMutableDictionary *skin = [@{
        @"id": [NSString stringWithFormat:@"imp-%@", NSUUID.UUID.UUIDString],
        @"name": fallbackName.length ? fallbackName : @"导入的皮肤",
        @"category": @"导入",
        @"bg": @"F7E8D8", @"key": @"FFF9F0", @"alt": @"F3D9BE",
        @"accent": @"E8A87C", @"text": @"6B4A2F",
        @"pattern": @1, @"deco": @0,
        @"target": @[@"both", @"system", @"wechat"][_targetSeg.selectedSegmentIndex],
    } mutableCopy];
    NSMutableDictionary *keyImages = [NSMutableDictionary dictionary];
    NSInteger imageCount = 0;
    for (NSString *path in files) {
        NSString *lower = [path lowercaseString];
        NSString *base = [[path lastPathComponent] stringByDeletingPathExtension];
        NSString *ext = [lower pathExtension];
        if ([@[ @"skin.json", @"theme.json", @"config.json"] containsObject:
                [lower lastPathComponent]]) {
            NSDictionary *json = [NSJSONSerialization JSONObjectWithData:files[path]
                                                                 options:0 error:nil];
            if ([json isKindOfClass:[NSDictionary class]]) {
                for (NSString *field in @[@"name", @"bg", @"key", @"alt", @"accent", @"text"]) {
                    if ([json[field] isKindOfClass:[NSString class]]) {
                        skin[field] = [json[field] stringByReplacingOccurrencesOfString:@"#"
                                                                              withString:@""];
                    }
                }
                if (json[@"pattern"]) skin[@"pattern"] = json[@"pattern"];
                if (json[@"deco"]) skin[@"deco"] = json[@"deco"];
            }
            continue;
        }
        if ([[lower lastPathComponent] isEqualToString:@"style.ini"]) {
            // WeChat skin style.ini, same colours as built-in theme import.
            NSString *ini = [[NSString alloc] initWithData:files[path]
                                                  encoding:NSUTF8StringEncoding];
            NSString *section = @"";
            for (NSString *rawLine in [ini componentsSeparatedByString:@"\n"]) {
                NSString *line = [rawLine stringByTrimmingCharactersInSet:
                    [NSCharacterSet whitespaceAndNewlineCharacterSet]];
                if ([line hasPrefix:@"["]) { section = line; continue; }
                NSArray<NSString *> *kv = [line componentsSeparatedByString:@"="];
                if (kv.count < 2) continue;
                NSString *value = [[kv[1] componentsSeparatedByString:@","].firstObject
                    stringByReplacingOccurrencesOfString:@"#" withString:@""];
                if (value.length > 6) value = [value substringToIndex:6];
                if ([section isEqualToString:@"[STYLE_NORMAL]"]) {
                    if ([kv[0] isEqualToString:@"BG"]) skin[@"key"] = value;
                    else if ([kv[0] isEqualToString:@"HLBG"]) skin[@"accent"] = value;
                    else if ([kv[0] isEqualToString:@"TINT"]) skin[@"text"] = value;
                } else if ([section isEqualToString:@"[STYLE_GRAY]"] &&
                           [kv[0] isEqualToString:@"BG"]) {
                    skin[@"alt"] = value;
                }
            }
            continue;
        }
        if (![@[@"png", @"jpg", @"jpeg", @"webp"] containsObject:ext]) continue;
        NSArray<NSString *> *parts = [path pathComponents];
        NSString *layout = nil;
        for (NSString *part in parts) {
            if ([part isEqualToString:@"26"]) layout = @"26";
            else if ([part isEqualToString:@"9"]) layout = @"9";
        }
        NSString *baseLower = [base lowercaseString];
        if ([@[@"background", @"bg", @"keyboard", @"wallpaper", @"背景"] containsObject:baseLower]) {
            NSString *b64 = KSRDownscaledBase64(files[path], 900);
            if (b64) { skin[@"bgImage"] = b64; imageCount++; }
            continue;
        }
        NSString *identity = KSRImportIdentity(base);
        // Keep every package image by its original name, identical to built-in.
        NSString *rawName = base;
        for (NSString *suffix in @[@"@3x", @"@2x", @"@1x"]) {
            if ([rawName hasSuffix:suffix])
                rawName = [rawName substringToIndex:rawName.length - suffix.length];
        }
        NSString *rawB64 = KSRDownscaledBase64(files[path], 200);
        if (rawB64 && !keyImages[rawName]) keyImages[rawName] = rawB64;
        if (!identity) { imageCount++; continue; }
        NSString *b64 = KSRDownscaledBase64(files[path], 200);
        if (!b64) continue;
        keyImages[layout ? [NSString stringWithFormat:@"%@:%@", layout, identity]
                         : identity] = b64;
        imageCount++;
    }
    if (keyImages.count) skin[@"keyImages"] = keyImages;
    NSMutableArray *imported = [[self importedSkins] mutableCopy];
    [imported insertObject:skin atIndex:0];
    KSRSetPrefValue(@"importedSkins", imported);
    KSRSetPrefValue(@"skinID", skin[@"id"]);
    KSRSetPrefValue(@"enabled", @YES);
    _status.text = [NSString stringWithFormat:@"✓ 已导入并应用「%@」（%ld 张图片）",
                    skin[@"name"], (long)imageCount];
    _status.textColor = [UIColor systemGreenColor];
    [_table reloadData];
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return (NSInteger)[self importedSkins].count;
}
- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return @"已导入的皮肤（左滑删除，点按应用）";
}
- (UITableViewCell *)tableView:(UITableView *)tableView
         cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *reuse = @"imported";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:reuse];
    if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle
                                              reuseIdentifier:reuse];
    NSDictionary *skin = [self importedSkins][indexPath.row];
    cell.textLabel.text = skin[@"name"];
    NSString *target = skin[@"target"];
    cell.detailTextLabel.text = [target isEqualToString:@"system"] ? @"只系统键盘"
        : ([target isEqualToString:@"wechat"] ? @"只微信输入法" : @"系统键盘 + 微信输入法");
    cell.detailTextLabel.textColor = [UIColor secondaryLabelColor];
    BOOL current = [KSRPrefString(@"skinID", @"") isEqualToString:skin[@"id"]];
    cell.accessoryType = current ? UITableViewCellAccessoryCheckmark
                                 : UITableViewCellAccessoryNone;
    return cell;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    NSDictionary *skin = [self importedSkins][indexPath.row];
    KSRSetPrefValue(@"skinID", skin[@"id"]);
    KSRSetPrefValue(@"enabled", @YES);
    _status.text = [NSString stringWithFormat:@"✓ 已应用「%@」", skin[@"name"]];
    _status.textColor = [UIColor systemGreenColor];
    [tableView reloadData];
}
- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)style
    forRowAtIndexPath:(NSIndexPath *)indexPath {
    if (style != UITableViewCellEditingStyleDelete) return;
    NSMutableArray *imported = [[self importedSkins] mutableCopy];
    NSDictionary *skin = imported[indexPath.row];
    [imported removeObjectAtIndex:indexPath.row];
    KSRSetPrefValue(@"importedSkins", imported);
    if ([KSRPrefString(@"skinID", @"") isEqualToString:skin[@"id"]]) {
        KSRSetPrefValue(@"skinID", @"custom");
    }
    [tableView reloadData];
}
@end
