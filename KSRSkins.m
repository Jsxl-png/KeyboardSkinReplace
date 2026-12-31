// 键盘皮肤替换 — 作者 Pgg
// 64 套内置皮肤：全部为程序生成的原创配色与花纹，不含第三方素材。
#import "KSRSkins.h"

NSArray<NSDictionary *> *KSRAllSkins(void) {
    static NSArray *skins = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        skins = @[
        @{@"id": @"skin01", @"name": @"奶油小熊", @"category": @"奶油", @"bg": @"F7E8D8", @"key": @"FFF9F0", @"alt": @"F3D9BE", @"accent": @"E8A87C", @"text": @"6B4A2F", @"pattern": @0, @"deco": @0},
        @{@"id": @"skin02", @"name": @"草莓牛奶", @"category": @"奶油", @"bg": @"FDE8EC", @"key": @"FFF7F8", @"alt": @"FAD3DC", @"accent": @"F28BA8", @"text": @"7A3B4F", @"pattern": @1, @"deco": @1},
        @{@"id": @"skin03", @"name": @"抹茶拿铁", @"category": @"清新", @"bg": @"E4EFE0", @"key": @"F7FBF3", @"alt": @"CFE3C6", @"accent": @"8FBC7A", @"text": @"3E5C35", @"pattern": @2, @"deco": @2},
        @{@"id": @"skin04", @"name": @"海盐柠檬", @"category": @"清新", @"bg": @"FFF3D6", @"key": @"FFFDF4", @"alt": @"FBE3A7", @"accent": @"F2C14E", @"text": @"6E5518", @"pattern": @3, @"deco": @3},
        @{@"id": @"skin05", @"name": @"薄荷汽水", @"category": @"清新", @"bg": @"DFF5EE", @"key": @"F4FFFB", @"alt": @"BFE9DB", @"accent": @"4FC3A1", @"text": @"1F5C4A", @"pattern": @0, @"deco": @4},
        @{@"id": @"skin06", @"name": @"蓝莓酸奶", @"category": @"奶油", @"bg": @"E3E9FA", @"key": @"F8FAFF", @"alt": @"C9D4F2", @"accent": @"7E97D8", @"text": @"33477A", @"pattern": @1, @"deco": @5},
        @{@"id": @"skin07", @"name": @"葡萄软糖", @"category": @"梦幻", @"bg": @"EFE4FA", @"key": @"FBF7FF", @"alt": @"DEC9F2", @"accent": @"A87ED8", @"text": @"4E3370", @"pattern": @2, @"deco": @6},
        @{@"id": @"skin08", @"name": @"蜜桃乌龙", @"category": @"奶油", @"bg": @"FDEBD9", @"key": @"FFF9F2", @"alt": @"F8D8B8", @"accent": @"EEA06B", @"text": @"7A4A26", @"pattern": @3, @"deco": @0},
        @{@"id": @"skin09", @"name": @"樱花落雪", @"category": @"梦幻", @"bg": @"FDEDF2", @"key": @"FFFAFC", @"alt": @"F8D3E0", @"accent": @"EE8FB0", @"text": @"7A3A52", @"pattern": @0, @"deco": @1},
        @{@"id": @"skin10", @"name": @"青提冰沙", @"category": @"清新", @"bg": @"EAF6DC", @"key": @"FBFFF5", @"alt": @"D5EBC0", @"accent": @"9CCB6B", @"text": @"44602A", @"pattern": @1, @"deco": @2},
        @{@"id": @"skin11", @"name": @"焦糖布丁", @"category": @"奶油", @"bg": @"F5E3C8", @"key": @"FFF8EA", @"alt": @"EBD0A4", @"accent": @"D69A4E", @"text": @"66431C", @"pattern": @2, @"deco": @3},
        @{@"id": @"skin12", @"name": @"椰香拿铁", @"category": @"奶油", @"bg": @"EFE6DA", @"key": @"FCF8F2", @"alt": @"DFCDB6", @"accent": @"B08D5F", @"text": @"57402A", @"pattern": @3, @"deco": @4},
        @{@"id": @"skin13", @"name": @"天空之城", @"category": @"清新", @"bg": @"DCEFFA", @"key": @"F5FBFF", @"alt": @"BBDDF2", @"accent": @"5FA8D3", @"text": @"274E63", @"pattern": @0, @"deco": @5},
        @{@"id": @"skin14", @"name": @"云朵棉花糖", @"category": @"梦幻", @"bg": @"F3E9FA", @"key": @"FDFBFF", @"alt": @"E4D2F5", @"accent": @"B794E0", @"text": @"513A73", @"pattern": @1, @"deco": @6},
        @{@"id": @"skin15", @"name": @"西瓜冰镇", @"category": @"清新", @"bg": @"FDE3E0", @"key": @"FFF8F6", @"alt": @"F8C8C2", @"accent": @"EE6B5E", @"text": @"75302A", @"pattern": @2, @"deco": @0},
        @{@"id": @"skin16", @"name": @"芒果糯米", @"category": @"奶油", @"bg": @"FFF0D2", @"key": @"FFFBEF", @"alt": @"FBE0AC", @"accent": @"F0B64F", @"text": @"70501A", @"pattern": @3, @"deco": @1},
        @{@"id": @"skin17", @"name": @"青花瓷", @"category": @"国风", @"bg": @"E8EEF5", @"key": @"FAFCFE", @"alt": @"CBD9E8", @"accent": @"4A6FA5", @"text": @"2C4258", @"pattern": @0, @"deco": @2},
        @{@"id": @"skin18", @"name": @"朱砂红墙", @"category": @"国风", @"bg": @"F6E3DC", @"key": @"FDF6F2", @"alt": @"EBC4B4", @"accent": @"C0453A", @"text": @"66271F", @"pattern": @1, @"deco": @3},
        @{@"id": @"skin19", @"name": @"竹林听雨", @"category": @"国风", @"bg": @"E2EDE3", @"key": @"F6FAF6", @"alt": @"C6DCC9", @"accent": @"5E8F66", @"text": @"2F4A34", @"pattern": @2, @"deco": @4},
        @{@"id": @"skin20", @"name": @"水墨江南", @"category": @"国风", @"bg": @"ECECEA", @"key": @"FAFAF8", @"alt": @"D6D6D0", @"accent": @"5A5A56", @"text": @"333331", @"pattern": @3, @"deco": @5},
        @{@"id": @"skin21", @"name": @"敦煌飞天", @"category": @"国风", @"bg": @"F3E4CE", @"key": @"FBF5E9", @"alt": @"E5CCA3", @"accent": @"B5762E", @"text": @"5E3E17", @"pattern": @0, @"deco": @6},
        @{@"id": @"skin22", @"name": @"故宫雪", @"category": @"国风", @"bg": @"F2EDE6", @"key": @"FDFBF7", @"alt": @"E0D4C2", @"accent": @"9A7B4F", @"text": @"4F3E27", @"pattern": @1, @"deco": @0},
        @{@"id": @"skin23", @"name": @"星空漫游", @"category": @"深色", @"bg": @"23263F", @"key": @"343856", @"alt": @"2B2F4A", @"accent": @"8E9BE8", @"text": @"EDEFFF", @"pattern": @2, @"deco": @1},
        @{@"id": @"skin24", @"name": @"午夜黑胶", @"category": @"深色", @"bg": @"1C1C1E", @"key": @"2E2E32", @"alt": @"26262A", @"accent": @"C9A86A", @"text": @"F2EDE4", @"pattern": @3, @"deco": @2},
        @{@"id": @"skin25", @"name": @"深海蓝鲸", @"category": @"深色", @"bg": @"16303F", @"key": @"23465A", @"alt": @"1D3A4A", @"accent": @"4FA3C4", @"text": @"E6F4FA", @"pattern": @0, @"deco": @3},
        @{@"id": @"skin26", @"name": @"赛博霓虹", @"category": @"深色", @"bg": @"1A1030", @"key": @"2A1B4A", @"alt": @"221540", @"accent": @"E04FD8", @"text": @"F5E9FF", @"pattern": @1, @"deco": @4},
        @{@"id": @"skin27", @"name": @"森林夜话", @"category": @"深色", @"bg": @"1E2E24", @"key": @"2E4536", @"alt": @"263A2D", @"accent": @"7FB069", @"text": @"EAF5EC", @"pattern": @2, @"deco": @5},
        @{@"id": @"skin28", @"name": @"酒红丝绒", @"category": @"深色", @"bg": @"33161F", @"key": @"4A2230", @"alt": @"3E1C28", @"accent": @"C45B72", @"text": @"FAE9ED", @"pattern": @3, @"deco": @6},
        @{@"id": @"skin29", @"name": @"石墨极简", @"category": @"简约", @"bg": @"E9E9EB", @"key": @"FFFFFF", @"alt": @"D8D8DC", @"accent": @"3A3A3C", @"text": @"1C1C1E", @"pattern": @0, @"deco": @0},
        @{@"id": @"skin30", @"name": @"纯白极简", @"category": @"简约", @"bg": @"F2F2F7", @"key": @"FFFFFF", @"alt": @"E5E5EA", @"accent": @"8E8E93", @"text": @"1C1C1E", @"pattern": @1, @"deco": @1},
        @{@"id": @"skin31", @"name": @"米白文艺", @"category": @"简约", @"bg": @"F5F0E8", @"key": @"FFFCF6", @"alt": @"E8DECE", @"accent": @"A68B64", @"text": @"4A3F2E", @"pattern": @2, @"deco": @2},
        @{@"id": @"skin32", @"name": @"灰蓝商务", @"category": @"简约", @"bg": @"E4E9EF", @"key": @"F7FAFC", @"alt": @"CBD6E2", @"accent": @"5B7A99", @"text": @"2E4256", @"pattern": @3, @"deco": @3},
        @{@"id": @"skin33", @"name": @"奶咖通勤", @"category": @"简约", @"bg": @"EDE4DA", @"key": @"FAF6F0", @"alt": @"DBCBB8", @"accent": @"96755A", @"text": @"4A3828", @"pattern": @0, @"deco": @4},
        @{@"id": @"skin34", @"name": @"雾粉日常", @"category": @"简约", @"bg": @"F6E8EA", @"key": @"FDF8F9", @"alt": @"EAD0D5", @"accent": @"C48B96", @"text": @"5E3A41", @"pattern": @1, @"deco": @5},
        @{@"id": @"skin35", @"name": @"彩虹糖豆", @"category": @"梦幻", @"bg": @"FFF1E6", @"key": @"FFFBF5", @"alt": @"FFE0C2", @"accent": @"FF8A5C", @"text": @"6E3B1F", @"pattern": @2, @"deco": @6},
        @{@"id": @"skin36", @"name": @"独角兽梦", @"category": @"梦幻", @"bg": @"FBEAF6", @"key": @"FFF8FC", @"alt": @"F3D2E8", @"accent": @"D87EC4", @"text": @"66355A", @"pattern": @3, @"deco": @0},
        @{@"id": @"skin37", @"name": @"星月童话", @"category": @"梦幻", @"bg": @"E6E9FA", @"key": @"F8F9FF", @"alt": @"CBD2F2", @"accent": @"7E8BD8", @"text": @"343C73", @"pattern": @0, @"deco": @1},
        @{@"id": @"skin38", @"name": @"云端漫步", @"category": @"梦幻", @"bg": @"E8F3FA", @"key": @"FAFDFF", @"alt": @"CFE6F2", @"accent": @"6FB3D6", @"text": @"2E5266", @"pattern": @1, @"deco": @2},
        @{@"id": @"skin39", @"name": @"落日橘海", @"category": @"梦幻", @"bg": @"FDE6D8", @"key": @"FFF9F3", @"alt": @"F8CBA8", @"accent": @"EE8452", @"text": @"733D20", @"pattern": @2, @"deco": @3},
        @{@"id": @"skin40", @"name": @"紫藤花开", @"category": @"梦幻", @"bg": @"EFE7F8", @"key": @"FBF8FE", @"alt": @"DFCFF0", @"accent": @"9A7AC4", @"text": @"46305E", @"pattern": @3, @"deco": @4},
        @{@"id": @"skin41", @"name": @"青柠苏打", @"category": @"清新", @"bg": @"EEF7DC", @"key": @"FCFFF4", @"alt": @"DCEEB8", @"accent": @"A8C256", @"text": @"4A5E24", @"pattern": @0, @"deco": @5},
        @{@"id": @"skin42", @"name": @"蜜瓜冰淇淋", @"category": @"奶油", @"bg": @"EAF6E4", @"key": @"FAFFF6", @"alt": @"D2EAC4", @"accent": @"8FC97A", @"text": @"3E5E30", @"pattern": @1, @"deco": @6},
        @{@"id": @"skin43", @"name": @"红豆奶茶", @"category": @"奶油", @"bg": @"F3E2DA", @"key": @"FBF5F1", @"alt": @"E4C6B8", @"accent": @"B07A5E", @"text": @"573A2C", @"pattern": @2, @"deco": @0},
        @{@"id": @"skin44", @"name": @"芋泥波波", @"category": @"奶油", @"bg": @"EFE6F2", @"key": @"FBF8FC", @"alt": @"DFCCE6", @"accent": @"A87AB8", @"text": @"4E355E", @"pattern": @3, @"deco": @1},
        @{@"id": @"skin45", @"name": @"黑糖珍珠", @"category": @"奶油", @"bg": @"EDE0D4", @"key": @"FAF4EC", @"alt": @"DCC4AC", @"accent": @"96684A", @"text": @"4A3220", @"pattern": @0, @"deco": @2},
        @{@"id": @"skin46", @"name": @"咸蛋黄酥", @"category": @"奶油", @"bg": @"FBECD2", @"key": @"FFF9EC", @"alt": @"F5D9A4", @"accent": @"E0A83E", @"text": @"664A14", @"pattern": @1, @"deco": @3},
        @{@"id": @"skin47", @"name": @"牛油果绿", @"category": @"清新", @"bg": @"E6F0DC", @"key": @"F9FCF3", @"alt": @"CCDFB4", @"accent": @"7FA653", @"text": @"3A5226", @"pattern": @2, @"deco": @4},
        @{@"id": @"skin48", @"name": @"冰川蓝", @"category": @"清新", @"bg": @"DEEFF5", @"key": @"F4FBFD", @"alt": @"BFE0EC", @"accent": @"57A8C4", @"text": @"26505E", @"pattern": @3, @"deco": @5},
        @{@"id": @"skin49", @"name": @"珊瑚礁", @"category": @"清新", @"bg": @"FDE8E2", @"key": @"FFF8F5", @"alt": @"F8CFC2", @"accent": @"EE7A5E", @"text": @"75362A", @"pattern": @0, @"deco": @6},
        @{@"id": @"skin50", @"name": @"薰衣草田", @"category": @"梦幻", @"bg": @"ECE6F7", @"key": @"FAF8FD", @"alt": @"D8CCEE", @"accent": @"9378C4", @"text": @"42305E", @"pattern": @1, @"deco": @0},
        @{@"id": @"skin51", @"name": @"玫瑰花园", @"category": @"梦幻", @"bg": @"F9E4E8", @"key": @"FDF7F8", @"alt": @"EFC6CE", @"accent": @"C45B72", @"text": @"5E2E3A", @"pattern": @2, @"deco": @1},
        @{@"id": @"skin52", @"name": @"向日葵田", @"category": @"清新", @"bg": @"FBF0CE", @"key": @"FFFBEC", @"alt": @"F5E0A0", @"accent": @"E3B93E", @"text": @"665114", @"pattern": @3, @"deco": @2},
        @{@"id": @"skin53", @"name": @"枫叶秋日", @"category": @"国风", @"bg": @"F6E2D2", @"key": @"FCF5EE", @"alt": @"EBC8AC", @"accent": @"C46A3A", @"text": @"5E341C", @"pattern": @0, @"deco": @3},
        @{@"id": @"skin54", @"name": @"梅花傲雪", @"category": @"国风", @"bg": @"F2E8EC", @"key": @"FBF7F8", @"alt": @"E2CBD2", @"accent": @"A84A5E", @"text": @"52242E", @"pattern": @1, @"deco": @4},
        @{@"id": @"skin55", @"name": @"荷塘月色", @"category": @"国风", @"bg": @"E2EFEA", @"key": @"F6FAF8", @"alt": @"C4DDD2", @"accent": @"5E9A82", @"text": @"2C4A3E", @"pattern": @2, @"deco": @5},
        @{@"id": @"skin56", @"name": @"大漠孤烟", @"category": @"国风", @"bg": @"F0E2CC", @"key": @"FAF4E8", @"alt": @"E0CCA4", @"accent": @"B08A4A", @"text": @"57431F", @"pattern": @3, @"deco": @6},
        @{@"id": @"skin57", @"name": @"极光之夜", @"category": @"深色", @"bg": @"14282E", @"key": @"20404A", @"alt": @"1A343C", @"accent": @"4FD8B8", @"text": @"E6FFF6", @"pattern": @0, @"deco": @0},
        @{@"id": @"skin58", @"name": @"电竞紫电", @"category": @"深色", @"bg": @"20142E", @"key": @"32204A", @"alt": @"281A3C", @"accent": @"9A5CE0", @"text": @"F0E6FF", @"pattern": @1, @"deco": @1},
        @{@"id": @"skin59", @"name": @"复古打字机", @"category": @"简约", @"bg": @"E8E0D2", @"key": @"FAF6EC", @"alt": @"D6C8AE", @"accent": @"7A6A4E", @"text": @"40382A", @"pattern": @2, @"deco": @2},
        @{@"id": @"skin60", @"name": @"马卡龙派对", @"category": @"梦幻", @"bg": @"FDEBF0", @"key": @"FFFAFB", @"alt": @"F8D2DC", @"accent": @"EE8FA8", @"text": @"73364A", @"pattern": @3, @"deco": @3},
        @{@"id": @"skin61", @"name": @"柠檬海盐", @"category": @"清新", @"bg": @"FDF3D8", @"key": @"FFFCF2", @"alt": @"F8E4AC", @"accent": @"E8C24A", @"text": @"66551A", @"pattern": @0, @"deco": @4},
        @{@"id": @"skin62", @"name": @"抹茶红豆", @"category": @"奶油", @"bg": @"E8EFE0", @"key": @"FAFCF5", @"alt": @"D0DEC0", @"accent": @"7FA663", @"text": @"3E522C", @"pattern": @1, @"deco": @5},
        @{@"id": @"skin63", @"name": @"焦糖玛奇朵", @"category": @"奶油", @"bg": @"F2E4D6", @"key": @"FBF6EF", @"alt": @"E2CBB2", @"accent": @"B07E52", @"text": @"573E26", @"pattern": @2, @"deco": @6},
        @{@"id": @"skin64", @"name": @"月光银灰", @"category": @"简约", @"bg": @"E6E8EC", @"key": @"FAFBFC", @"alt": @"D0D4DC", @"accent": @"7A8494", @"text": @"363E4A", @"pattern": @3, @"deco": @0},
        ];
    });
    return skins;
}

NSDictionary *KSRSkinWithID(NSString *skinID) {
    for (NSDictionary *skin in KSRAllSkins()) {
        if ([skin[@"id"] isEqualToString:skinID]) return skin;
    }
    return KSRAllSkins().firstObject;
}

NSDictionary *KSRCurrentSkin(void) {
    NSString *skinID = KSRPrefString(@"skinID", @"skin01");
    if ([skinID isEqualToString:@"custom"]) {
        return @{@"id": @"custom", @"name": @"我的自定义", @"category": @"自定义",
                  @"bg": KSRPrefString(@"customBg", @"F7E8D8"),
                  @"key": KSRPrefString(@"customKey", @"FFF9F0"),
                  @"alt": KSRPrefString(@"customAlt", @"F3D9BE"),
                  @"accent": KSRPrefString(@"customAccent", @"E8A87C"),
                  @"text": KSRPrefString(@"customText", @"6B4A2F"),
                  @"pattern": @(KSRPrefDouble(@"customPattern", 1)),
                  @"deco": @(KSRPrefDouble(@"customDeco", 1))};
    }
    if ([skinID hasPrefix:@"imp-"]) {
        NSArray *imported = KSRPrefValue(@"importedSkins");
        if ([imported isKindOfClass:[NSArray class]]) {
            for (NSDictionary *skin in imported) {
                if ([skin[@"id"] isEqualToString:skinID]) return skin;
            }
        }
    }
    return KSRSkinWithID(skinID);
}

UIColor *KSRColorFromHex(NSString *hex) {
    if (![hex isKindOfClass:[NSString class]]) return [UIColor whiteColor];
    NSString *s = [hex stringByReplacingOccurrencesOfString:@"#" withString:@""];
    if (s.length != 6) return [UIColor whiteColor];
    unsigned int v = 0;
    [[NSScanner scannerWithString:s] scanHexInt:&v];
    return [UIColor colorWithRed:((v >> 16) & 0xFF) / 255.0
                           green:((v >> 8) & 0xFF) / 255.0
                            blue:(v & 0xFF) / 255.0 alpha:1.0];
}

NSString *KSRHexFromColor(UIColor *color) {
    CGFloat r = 0, g = 0, b = 0, a = 0;
    [color getRed:&r green:&g blue:&b alpha:&a];
    return [NSString stringWithFormat:@"%02X%02X%02X",
            (int)lround(r * 255), (int)lround(g * 255), (int)lround(b * 255)];
}

UIColor *KSRMixColors(UIColor *a, UIColor *b, CGFloat ratio) {
    CGFloat ar=0, ag=0, ab=0, aa=0, br=0, bg=0, bb=0, ba=0;
    [a getRed:&ar green:&ag blue:&ab alpha:&aa];
    [b getRed:&br green:&bg blue:&bb alpha:&ba];
    return [UIColor colorWithRed:ar + (br - ar) * ratio
                           green:ag + (bg - ag) * ratio
                            blue:ab + (bb - ab) * ratio alpha:1.0];
}

#pragma mark - Preferences

id KSRPrefValue(NSString *key) {
    @try {
        CFPreferencesAppSynchronize((__bridge CFStringRef)kKSRPrefsDomain);
        CFPropertyListRef value = CFPreferencesCopyAppValue(
            (__bridge CFStringRef)key, (__bridge CFStringRef)kKSRPrefsDomain);
        if (value) return CFBridgingRelease(value);
    } @catch (__unused NSException *e) {}
    // Fallback: the mobile user's preference file (rootless / roothide / rootful).
    for (NSString *path in @[@"/var/mobile/Library/Preferences/com.pgg.keyboardskinreplace.plist",
                             @"/var/jb/var/mobile/Library/Preferences/com.pgg.keyboardskinreplace.plist"]) {
        NSDictionary *prefs = [NSDictionary dictionaryWithContentsOfFile:path];
        if (prefs[key]) return prefs[key];
    }
    return nil;
}

BOOL KSRPrefBool(NSString *key, BOOL fallback) {
    id v = KSRPrefValue(key);
    return v ? [v boolValue] : fallback;
}

double KSRPrefDouble(NSString *key, double fallback) {
    id v = KSRPrefValue(key);
    return v ? [v doubleValue] : fallback;
}

NSString *KSRPrefString(NSString *key, NSString *fallback) {
    id v = KSRPrefValue(key);
    return [v isKindOfClass:[NSString class]] && [v length] ? v : fallback;
}

void KSRSetPrefValue(NSString *key, id value) {
    CFPreferencesSetAppValue((__bridge CFStringRef)key,
                             (__bridge CFPropertyListRef)value,
                             (__bridge CFStringRef)kKSRPrefsDomain);
    CFPreferencesAppSynchronize((__bridge CFStringRef)kKSRPrefsDomain);
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
        (__bridge CFStringRef)kKSRPrefsChanged, NULL, NULL, YES);
}

#pragma mark - Per-key overrides

NSDictionary *KSRKeyOverride(NSString *layout, NSString *identity) {
    if (!layout.length || !identity.length) return nil;
    NSDictionary *all = KSRPrefValue(@"keyOverrides");
    if (![all isKindOfClass:[NSDictionary class]]) return nil;
    NSDictionary *value = all[[NSString stringWithFormat:@"%@:%@", layout, identity]];
    return [value isKindOfClass:[NSDictionary class]] ? value : nil;
}

void KSRSetKeyOverride(NSString *layout, NSString *identity, NSDictionary *override) {
    NSMutableDictionary *all = [KSRPrefValue(@"keyOverrides") mutableCopy]
        ?: [NSMutableDictionary dictionary];
    NSString *key = [NSString stringWithFormat:@"%@:%@", layout, identity];
    if (override.count) all[key] = override;
    else [all removeObjectForKey:key];
    KSRSetPrefValue(@"keyOverrides", all);
}

void KSRClearAllKeyOverrides(NSString *layout) {
    NSMutableDictionary *all = [KSRPrefValue(@"keyOverrides") mutableCopy]
        ?: [NSMutableDictionary dictionary];
    NSString *prefix = [layout stringByAppendingString:@":"];
    for (NSString *key in [all.allKeys copy]) {
        if ([key hasPrefix:prefix]) [all removeObjectForKey:key];
    }
    KSRSetPrefValue(@"keyOverrides", all);
}

NSArray<NSDictionary *> *KSRMergedGroups(NSString *layout) {
    NSDictionary *all = KSRPrefValue(@"mergedGroups");
    NSArray *groups = [all isKindOfClass:[NSDictionary class]] ? all[layout] : nil;
    return [groups isKindOfClass:[NSArray class]] ? groups : @[];
}
void KSRSetMergedGroups(NSString *layout, NSArray<NSDictionary *> *groups) {
    NSMutableDictionary *all = [KSRPrefValue(@"mergedGroups") mutableCopy]
        ?: [NSMutableDictionary dictionary];
    if (groups.count) all[layout] = groups; else [all removeObjectForKey:layout];
    KSRSetPrefValue(@"mergedGroups", all);
}
