// 键盘皮肤替换 — 作者 Pgg
// 64 套内置皮肤：按用户参考视频中的主题名称与配色风格程序生成，不含第三方素材文件。
#import "KSRSkins.h"

NSArray<NSDictionary *> *KSRAllSkins(void) {
    static NSArray *skins = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        skins = @[
        @{@"id": @"skin01", @"name": @"薄荷星", @"category": @"清新", @"bg": @"DFF2E8", @"key": @"FFFFFF", @"alt": @"B9DFCE", @"accent": @"63C7A5", @"text": @"23473B", @"motif": @"⭐", @"pattern": @1, @"deco": @1},
        @{@"id": @"skin02", @"name": @"黑白气泡", @"category": @"简约", @"bg": @"E9E9EC", @"key": @"FFFFFF", @"alt": @"2E2E33", @"accent": @"1C1C1E", @"text": @"1C1C1E", @"motif": @"🫧", @"pattern": @2, @"deco": @2},
        @{@"id": @"skin03", @"name": @"小红花·雾紫丁香", @"category": @"清新", @"bg": @"EAE4F4", @"key": @"FBFAFE", @"alt": @"CFC2E6", @"accent": @"9A82C4", @"text": @"46365E", @"motif": @"🌸", @"pattern": @3, @"deco": @3},
        @{@"id": @"skin04", @"name": @"奶霜炭灰·小猫日记", @"category": @"简约", @"bg": @"E4E2DE", @"key": @"FAF8F4", @"alt": @"3A3A3C", @"accent": @"8A8378", @"text": @"33302B", @"motif": @"🐱", @"pattern": @0, @"deco": @4},
        @{@"id": @"skin05", @"name": @"海盐苏打·晴空云鲸", @"category": @"简约", @"bg": @"DCEFF7", @"key": @"F7FCFE", @"alt": @"B7DCEC", @"accent": @"5FA8C9", @"text": @"27505F", @"motif": @"🐳", @"pattern": @1, @"deco": @5},
        @{@"id": @"skin06", @"name": @"抹茶小熊·京都茶席", @"category": @"萌宠", @"bg": @"E3EFE0", @"key": @"F8FCF4", @"alt": @"C4DDB8", @"accent": @"7FAE6B", @"text": @"38512E", @"motif": @"🐻", @"pattern": @2, @"deco": @6},
        @{@"id": @"skin07", @"name": @"送你一朵小红花·玫瑰茶调", @"category": @"清新", @"bg": @"F8E2E6", @"key": @"FDF7F8", @"alt": @"EFC2CC", @"accent": @"C45B72", @"text": @"5E2E3A", @"motif": @"🌸", @"pattern": @3, @"deco": @0},
        @{@"id": @"skin08", @"name": @"银灰胶片·黑白纪实", @"category": @"简约", @"bg": @"E9E9EC", @"key": @"FFFFFF", @"alt": @"2E2E33", @"accent": @"1C1C1E", @"text": @"1C1C1E", @"motif": @"🎞️", @"pattern": @0, @"deco": @1},
        @{@"id": @"skin09", @"name": @"微彩虹光·马卡龙", @"category": @"清新", @"bg": @"FDEBF0", @"key": @"FFFAFB", @"alt": @"F6D2DE", @"accent": @"EE8FA8", @"text": @"73364A", @"motif": @"🍬", @"pattern": @1, @"deco": @2},
        @{@"id": @"skin10", @"name": @"焦糖可颂·巴黎晨烤", @"category": @"奶油", @"bg": @"F3E2CC", @"key": @"FBF5E9", @"alt": @"E2C69E", @"accent": @"B07E42", @"text": @"573E1E", @"motif": @"🥐", @"pattern": @2, @"deco": @3},
        @{@"id": @"skin11", @"name": @"墨韵小狐·留白水墨", @"category": @"简约", @"bg": @"ECECE8", @"key": @"FAFAF7", @"alt": @"D2D2CC", @"accent": @"55554F", @"text": @"30302D", @"motif": @"🦊", @"pattern": @3, @"deco": @4},
        @{@"id": @"skin12", @"name": @"一二布布·奶咖贴贴", @"category": @"奶油", @"bg": @"EFE3D4", @"key": @"FBF6EE", @"alt": @"DEC9AE", @"accent": @"A87F5C", @"text": @"4E3A26", @"motif": @"🐰", @"pattern": @0, @"deco": @5},
        @{@"id": @"skin13", @"name": @"灰绿松鼠·森林盐系", @"category": @"简约", @"bg": @"E0EBDD", @"key": @"F6FAF3", @"alt": @"BFD6B8", @"accent": @"63915E", @"text": @"2E4A2C", @"motif": @"🐿️", @"pattern": @1, @"deco": @6},
        @{@"id": @"skin14", @"name": @"微光闪耀·星夜流萤", @"category": @"深色", @"bg": @"23263F", @"key": @"343856", @"alt": @"2B2F4A", @"accent": @"8E9BE8", @"text": @"EDEFFF", @"motif": @"✨", @"pattern": @2, @"deco": @0},
        @{@"id": @"skin15", @"name": @"Line缝线·颜文字布艺", @"category": @"清新", @"bg": @"F4EEE3", @"key": @"FCF9F2", @"alt": @"E2D5BC", @"accent": @"A68B64", @"text": @"4A3F2C", @"motif": @"🧵", @"pattern": @3, @"deco": @1},
        @{@"id": @"skin16", @"name": @"团子熊猫·极简奶白", @"category": @"简约", @"bg": @"F6F2EA", @"key": @"FFFDFA", @"alt": @"E7DCC8", @"accent": @"B09A72", @"text": @"4E4330", @"motif": @"🐼", @"pattern": @0, @"deco": @2},
        @{@"id": @"skin17", @"name": @"天使糯米团·奶油蓝胖", @"category": @"奶油", @"bg": @"E2ECF7", @"key": @"F8FBFE", @"alt": @"C2D6EE", @"accent": @"7EA6D8", @"text": @"2E4A66", @"motif": @"🍡", @"pattern": @1, @"deco": @3},
        @{@"id": @"skin18", @"name": @"奶杏桃子·柔和盐桃", @"category": @"简约", @"bg": @"FBE9DE", @"key": @"FFF9F4", @"alt": @"F4CFB8", @"accent": @"E89A72", @"text": @"6E422A", @"motif": @"🍑", @"pattern": @2, @"deco": @4},
        @{@"id": @"skin19", @"name": @"奶油小狗·莓果野餐", @"category": @"萌宠", @"bg": @"F9E4EA", @"key": @"FDF7F9", @"alt": @"EFC2D0", @"accent": @"C45B7E", @"text": @"5E2E40", @"motif": @"🐶", @"pattern": @3, @"deco": @5},
        @{@"id": @"skin20", @"name": @"奶油折耳·彩铅手账", @"category": @"奶油", @"bg": @"FDF0DC", @"key": @"FFFBF2", @"alt": @"F6DCB2", @"accent": @"E8A84E", @"text": @"664A1A", @"motif": @"🐱", @"pattern": @0, @"deco": @6},
        @{@"id": @"skin21", @"name": @"奶蓝OK小白熊·软萌手绘", @"category": @"奶油", @"bg": @"E0EDF8", @"key": @"F7FBFE", @"alt": @"BDD8EE", @"accent": @"6FA8D8", @"text": @"2A4E6E", @"motif": @"🐻", @"pattern": @1, @"deco": @0},
        @{@"id": @"skin22", @"name": @"小猫主厨·黑白甜点", @"category": @"简约", @"bg": @"E9E9EC", @"key": @"FFFFFF", @"alt": @"2E2E33", @"accent": @"1C1C1E", @"text": @"1C1C1E", @"motif": @"🐱", @"pattern": @2, @"deco": @1},
        @{@"id": @"skin23", @"name": @"小猫日常·笔记本简笔", @"category": @"萌宠", @"bg": @"F2F0EA", @"key": @"FCFBF8", @"alt": @"DDD8CC", @"accent": @"8A8272", @"text": @"403B30", @"motif": @"🐱", @"pattern": @3, @"deco": @2},
        @{@"id": @"skin24", @"name": @"小红花·抹茶春山", @"category": @"清新", @"bg": @"E3EFE0", @"key": @"F8FCF4", @"alt": @"C4DDB8", @"accent": @"7FAE6B", @"text": @"38512E", @"motif": @"🌸", @"pattern": @0, @"deco": @3},
        @{@"id": @"skin25", @"name": @"小红花·极简黑白", @"category": @"简约", @"bg": @"E9E9EC", @"key": @"FFFFFF", @"alt": @"2E2E33", @"accent": @"1C1C1E", @"text": @"1C1C1E", @"motif": @"🌸", @"pattern": @1, @"deco": @4},
        @{@"id": @"skin26", @"name": @"小红花·焦糖拿铁", @"category": @"奶油", @"bg": @"F3E2CC", @"key": @"FBF5E9", @"alt": @"E2C69E", @"accent": @"B07E42", @"text": @"573E1E", @"motif": @"🌸", @"pattern": @2, @"deco": @5},
        @{@"id": @"skin27", @"name": @"小红花·蓝铃海盐", @"category": @"简约", @"bg": @"DCEFF7", @"key": @"F7FCFE", @"alt": @"B7DCEC", @"accent": @"5FA8C9", @"text": @"27505F", @"motif": @"🌸", @"pattern": @3, @"deco": @6},
        @{@"id": @"skin28", @"name": @"星漫魔魅·酷灰涂鸦", @"category": @"深色", @"bg": @"E2E2E6", @"key": @"F8F8FA", @"alt": @"3A3A42", @"accent": @"7A7A88", @"text": @"2A2A30", @"motif": @"😈", @"pattern": @0, @"deco": @0},
        @{@"id": @"skin29", @"name": @"星夜狐狸·银墨童话", @"category": @"深色", @"bg": @"23263F", @"key": @"343856", @"alt": @"2B2F4A", @"accent": @"8E9BE8", @"text": @"EDEFFF", @"motif": @"🦊", @"pattern": @1, @"deco": @1},
        @{@"id": @"skin30", @"name": @"晴空柴犬·邮票漫游", @"category": @"萌宠", @"bg": @"DFF0FA", @"key": @"F7FCFE", @"alt": @"B9DFF2", @"accent": @"57A8D8", @"text": @"26506E", @"motif": @"🐕", @"pattern": @2, @"deco": @2},
        @{@"id": @"skin31", @"name": @"极简企鹅·冰川黑白", @"category": @"简约", @"bg": @"E9E9EC", @"key": @"FFFFFF", @"alt": @"2E2E33", @"accent": @"1C1C1E", @"text": @"1C1C1E", @"motif": @"🐧", @"pattern": @3, @"deco": @3},
        @{@"id": @"skin32", @"name": @"极简留白·炭黑标签", @"category": @"简约", @"bg": @"E8E8E6", @"key": @"FFFFFF", @"alt": @"2A2A2A", @"accent": @"555550", @"text": @"222220", @"motif": @"·", @"pattern": @0, @"deco": @4},
        @{@"id": @"skin33", @"name": @"极简纸鹤·折纸黑白", @"category": @"简约", @"bg": @"E9E9EC", @"key": @"FFFFFF", @"alt": @"2E2E33", @"accent": @"1C1C1E", @"text": @"1C1C1E", @"motif": @"🕊️", @"pattern": @1, @"deco": @5},
        @{@"id": @"skin34", @"name": @"极简草帽·黑白灰", @"category": @"简约", @"bg": @"E9E9EC", @"key": @"FFFFFF", @"alt": @"2E2E33", @"accent": @"1C1C1E", @"text": @"1C1C1E", @"motif": @"👒", @"pattern": @2, @"deco": @6},
        @{@"id": @"skin35", @"name": @"极简荧光·炫彩符号", @"category": @"简约", @"bg": @"EAF7DC", @"key": @"FCFFF4", @"alt": @"D2ECAC", @"accent": @"8FC93E", @"text": @"405E1A", @"motif": @"💡", @"pattern": @3, @"deco": @0},
        @{@"id": @"skin36", @"name": @"极简黑胶·爵士留白", @"category": @"简约", @"bg": @"1E1E20", @"key": @"303034", @"alt": @"26262A", @"accent": @"C9A86A", @"text": @"F2EDE2", @"motif": @"💿", @"pattern": @0, @"deco": @1},
        @{@"id": @"skin37", @"name": @"枫林晚·落叶秋语", @"category": @"清新", @"bg": @"F6E0CE", @"key": @"FCF4EC", @"alt": @"EAC2A2", @"accent": @"C46A3A", @"text": @"5E341C", @"motif": @"🍁", @"pattern": @1, @"deco": @2},
        @{@"id": @"skin38", @"name": @"水墨仙鹤·松雪留白", @"category": @"简约", @"bg": @"ECECE8", @"key": @"FAFAF7", @"alt": @"D2D2CC", @"accent": @"55554F", @"text": @"30302D", @"motif": @"🪽", @"pattern": @2, @"deco": @3},
        @{@"id": @"skin39", @"name": @"漫画小猫·日系分镜", @"category": @"萌宠", @"bg": @"FDECEC", @"key": @"FFFAFA", @"alt": @"F4C8C8", @"accent": @"D85C5C", @"text": @"662E2E", @"motif": @"🐱", @"pattern": @3, @"deco": @4},
        @{@"id": @"skin40", @"name": @"灰粉柴犬·盐系奶柴", @"category": @"简约", @"bg": @"F0E4E6", @"key": @"FBF7F8", @"alt": @"DCC2C8", @"accent": @"B07E8A", @"text": @"52363E", @"motif": @"🐕", @"pattern": @0, @"deco": @5},
        @{@"id": @"skin41", @"name": @"灰豆小羊·绒霜棉云", @"category": @"清新", @"bg": @"F2EDE6", @"key": @"FCFAF6", @"alt": @"E0D4C2", @"accent": @"A89478", @"text": @"4E4230", @"motif": @"🐑", @"pattern": @1, @"deco": @6},
        @{@"id": @"skin42", @"name": @"炭灰柯基·短腿盐系", @"category": @"简约", @"bg": @"E4E2DE", @"key": @"FAF8F4", @"alt": @"3A3A3C", @"accent": @"8A8378", @"text": @"33302B", @"motif": @"🐕", @"pattern": @2, @"deco": @0},
        @{@"id": @"skin43", @"name": @"烟灰蓝鲸·静海手账", @"category": @"萌宠", @"bg": @"E0E8F0", @"key": @"F7FAFC", @"alt": @"BECFE0", @"accent": @"6B8CA8", @"text": @"2E465C", @"motif": @"🐳", @"pattern": @3, @"deco": @1},
        @{@"id": @"skin44", @"name": @"焦糖海盐·极简布丁", @"category": @"简约", @"bg": @"DCEFF7", @"key": @"F7FCFE", @"alt": @"B7DCEC", @"accent": @"5FA8C9", @"text": @"27505F", @"motif": @"🍮", @"pattern": @0, @"deco": @2},
        @{@"id": @"skin45", @"name": @"燕麦拿铁·奶油咖啡", @"category": @"奶油", @"bg": @"EFE0CE", @"key": @"FAF4EA", @"alt": @"DEC2A0", @"accent": @"A87A4E", @"text": @"503A22", @"motif": @"☕", @"pattern": @1, @"deco": @3},
        @{@"id": @"skin46", @"name": @"盐系小鸭·奶油黄油", @"category": @"简约", @"bg": @"FBF0CE", @"key": @"FFFBEC", @"alt": @"F2DC9E", @"accent": @"DDB23E", @"text": @"665114", @"motif": @"🦆", @"pattern": @2, @"deco": @4},
        @{@"id": @"skin47", @"name": @"蓝格蝴蝶结·奶熊兔兔", @"category": @"萌宠", @"bg": @"E2EAF6", @"key": @"F8FAFE", @"alt": @"C0D2EC", @"accent": @"6B8FC9", @"text": @"2C4466", @"motif": @"🎀", @"pattern": @3, @"deco": @5},
        @{@"id": @"skin48", @"name": @"蓝莓酸奶·冷感手账", @"category": @"奶油", @"bg": @"E4EAF8", @"key": @"F8FAFE", @"alt": @"C6D2EE", @"accent": @"7E97D8", @"text": @"33477A", @"motif": @"🫐", @"pattern": @0, @"deco": @6},
        @{@"id": @"skin49", @"name": @"蓝铃鲸鱼·琉璃海风", @"category": @"萌宠", @"bg": @"E0EAF6", @"key": @"F7FAFE", @"alt": @"BCCFEC", @"accent": @"6B8FC9", @"text": @"2C4466", @"motif": @"🔔", @"pattern": @1, @"deco": @0},
        @{@"id": @"skin50", @"name": @"薄荷巧猫·奶霜可可", @"category": @"萌宠", @"bg": @"DFF2E8", @"key": @"FFFFFF", @"alt": @"B9DFCE", @"accent": @"63C7A5", @"text": @"23473B", @"motif": @"🐱", @"pattern": @2, @"deco": @1},
        @{@"id": @"skin51", @"name": @"软萌手账·幽灵小猫", @"category": @"萌宠", @"bg": @"ECEAF4", @"key": @"FAF9FC", @"alt": @"D2CCE4", @"accent": @"8A7EC4", @"text": @"3E3560", @"motif": @"🐱", @"pattern": @3, @"deco": @2},
        @{@"id": @"skin52", @"name": @"铃兰白兔·水彩花信", @"category": @"萌宠", @"bg": @"EAF4E8", @"key": @"FAFCF8", @"alt": @"CCDFC6", @"accent": @"7FAE72", @"text": @"38512E", @"motif": @"🐰", @"pattern": @0, @"deco": @3},
        @{@"id": @"skin53", @"name": @"银盐胶片·复古相机", @"category": @"简约", @"bg": @"EDE4D4", @"key": @"FAF6EC", @"alt": @"D8C6A6", @"accent": @"96784E", @"text": @"463A24", @"motif": @"🎞️", @"pattern": @1, @"deco": @4},
        @{@"id": @"skin54", @"name": @"雾玫瑰猫·法式丝带", @"category": @"萌宠", @"bg": @"F8E2E6", @"key": @"FDF7F8", @"alt": @"EFC2CC", @"accent": @"C45B72", @"text": @"5E2E3A", @"motif": @"🌹", @"pattern": @2, @"deco": @5},
        @{@"id": @"skin55", @"name": @"雾紫云朵·晚风手账", @"category": @"清新", @"bg": @"EAE4F4", @"key": @"FBFAFE", @"alt": @"CFC2E6", @"accent": @"9A82C4", @"text": @"46365E", @"motif": @"☁️", @"pattern": @3, @"deco": @6},
        @{@"id": @"skin56", @"name": @"雾蓝小象·盐系晨雾", @"category": @"简约", @"bg": @"E2EAF2", @"key": @"F8FBFC", @"alt": @"C2D4E2", @"accent": @"7496B0", @"text": @"304A5C", @"motif": @"🐘", @"pattern": @0, @"deco": @0},
        @{@"id": @"skin57", @"name": @"韩系盐白·纸笺拼贴", @"category": @"简约", @"bg": @"F2F0EC", @"key": @"FCFBF9", @"alt": @"DEDBD2", @"accent": @"9A9484", @"text": @"403E36", @"motif": @"✉️", @"pattern": @1, @"deco": @1},
        @{@"id": @"skin58", @"name": @"黑白双照·极简盐系", @"category": @"简约", @"bg": @"E9E9EC", @"key": @"FFFFFF", @"alt": @"2E2E33", @"accent": @"1C1C1E", @"text": @"1C1C1E", @"motif": @"📸", @"pattern": @2, @"deco": @2},
        @{@"id": @"skin59", @"name": @"黑白波点·胖猪双宝", @"category": @"简约", @"bg": @"E9E9EC", @"key": @"FFFFFF", @"alt": @"2E2E33", @"accent": @"1C1C1E", @"text": @"1C1C1E", @"motif": @"🐷", @"pattern": @3, @"deco": @3},
        @{@"id": @"skin60", @"name": @"鼠尾草席·晨林笔记", @"category": @"萌宠", @"bg": @"E4EDE0", @"key": @"F8FBF5", @"alt": @"C6DCC0", @"accent": @"7A9E72", @"text": @"364E30", @"motif": @"🌿", @"pattern": @0, @"deco": @4},
        @{@"id": @"skin61", @"name": @"蓝色大肥鱼", @"category": @"萌宠", @"bg": @"D8ECF8", @"key": @"F4FAFE", @"alt": @"AED6F0", @"accent": @"3E8FC9", @"text": @"1E4A66", @"motif": @"🐟", @"pattern": @1, @"deco": @5},
        @{@"id": @"skin62", @"name": @"Line缝线·微信适配", @"category": @"清新", @"bg": @"F6F2EA", @"key": @"FFFDFA", @"alt": @"E7DCC8", @"accent": @"B09A72", @"text": @"4E4330", @"motif": @"✿", @"pattern": @2, @"deco": @6},
        @{@"id": @"skin63", @"name": @"奶油草莓·云朵小熊", @"category": @"萌宠", @"bg": @"FDE8EC", @"key": @"FFF7F8", @"alt": @"FAD3DC", @"accent": @"F28BA8", @"text": @"7A3B4F", @"motif": @"🐻", @"pattern": @3, @"deco": @0},
        @{@"id": @"skin64", @"name": @"薄荷奶绿·清凉一夏", @"category": @"奶油", @"bg": @"DFF2E8", @"key": @"FFFFFF", @"alt": @"B9DFCE", @"accent": @"63C7A5", @"text": @"23473B", @"motif": @"🍵", @"pattern": @0, @"deco": @1},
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
