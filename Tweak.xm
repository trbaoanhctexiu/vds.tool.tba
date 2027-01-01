#import <UIKit/UIKit.h>

@interface VDSToolTbaoAnh : NSObject
@property (nonatomic, strong) UIButton *floatingBtn;
@property (nonatomic, strong) UIView *menuView;
@property (nonatomic, strong) UIView *featuresView;
@property (nonatomic, strong) UIView *infoView;
@property (nonatomic, strong) UIButton *tabFeaturesBtn;
@property (nonatomic, strong) UIButton *tabInfoBtn;
@property (nonatomic, assign) BOOL isAutoFillEnabled;

+ (instancetype)shared;
- (void)setup;
@end

@implementation VDSToolTbaoAnh

+ (instancetype)shared {
    static VDSToolTbaoAnh *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[self alloc] init];
        instance.isAutoFillEnabled = YES;
    });
    return instance;
}

- (void)setup {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        UIWindow *window = [UIApplication sharedApplication].keyWindow;
        if (!window || self.floatingBtn) return;

        // 1. NÚT HOME ẢO HỒNG NGÔI SAO
        self.floatingBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        self.floatingBtn.frame = CGRectMake(20, 250, 54, 54);
        self.floatingBtn.layer.cornerRadius = 27;
        self.floatingBtn.backgroundColor = [UIColor colorWithRed:1.00 green:0.82 blue:0.86 alpha:0.95]; // Hồng pastel
        self.floatingBtn.layer.borderWidth = 1.5;
        self.floatingBtn.layer.borderColor = [UIColor colorWithRed:1.00 green:0.55 blue:0.65 alpha:1.0].CGColor;
        
        [self.floatingBtn setTitle:@"★" forState:UIControlStateNormal];
        [self.floatingBtn setTitleColor:[UIColor colorWithRed:0.95 green:0.35 blue:0.48 alpha:1.0] forState:UIControlStateNormal];
        self.floatingBtn.titleLabel.font = [UIFont systemFontOfSize:26 weight:UIFontWeightBold];
        self.floatingBtn.alpha = 0.8;

        [self.floatingBtn addTarget:self action:@selector(toggleMenu) forControlEvents:UIControlEventTouchUpInside];

        // Kéo thả tự bám mép màn hình
        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
        [self.floatingBtn addGestureRecognizer:pan];

        [window addSubview:self.floatingBtn];
        [self buildMenuInWindow:window];
    });
}

// Xử lý kéo thả nút Home
- (void)handlePan:(UIPanGestureRecognizer *)pan {
    UIWindow *window = self.floatingBtn.superview;
    if (!window) return;

    CGPoint translation = [pan translationInView:window];
    CGPoint newCenter = CGPointMake(self.floatingBtn.center.x + translation.x, self.floatingBtn.center.y + translation.y);
    self.floatingBtn.center = newCenter;
    [pan setTranslation:CGPointZero inView:window];

    if (pan.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.15 animations:^{ self.floatingBtn.alpha = 1.0; }];
    } else if (pan.state == UIGestureRecognizerStateEnded) {
        CGFloat halfW = self.floatingBtn.frame.size.width / 2.0;
        CGFloat targetX = (newCenter.x < window.bounds.size.width / 2.0) ? (halfW + 10) : (window.bounds.size.width - halfW - 10);
        CGFloat targetY = MAX(80, MIN(window.bounds.size.height - 80, newCenter.y));

        [UIView animateWithDuration:0.25 animations:^{
            self.floatingBtn.center = CGPointMake(targetX, targetY);
        }];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            if (self.menuView.hidden) {
                [UIView animateWithDuration:0.3 animations:^{ self.floatingBtn.alpha = 0.65; }];
            }
        });
    }
}

// 2. XÂY DỰNG BẢNG MENU GỘP
- (void)buildMenuInWindow:(UIWindow *)window {
    CGFloat w = 290;
    CGFloat h = 370;
    self.menuView = [[UIView alloc] initWithFrame:CGRectMake((window.bounds.size.width - w)/2, (window.bounds.size.height - h)/2, w, h)];
    self.menuView.backgroundColor = [UIColor colorWithRed:1.00 green:0.96 blue:0.97 alpha:0.97];
    self.menuView.layer.cornerRadius = 24;
    self.menuView.layer.borderWidth = 1.5;
    self.menuView.layer.borderColor = [UIColor colorWithRed:1.00 green:0.75 blue:0.80 alpha:0.8].CGColor;
    self.menuView.hidden = YES;

    self.menuView.layer.shadowColor = [UIColor colorWithRed:0.90 green:0.40 blue:0.50 alpha:1.0].CGColor;
    self.menuView.layer.shadowOffset = CGSizeMake(0, 4);
    self.menuView.layer.shadowOpacity = 0.15;
    self.menuView.layer.shadowRadius = 12;

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(18, 16, w - 60, 26)];
    title.text = @"✨ tool vds's tbao ah";
    title.textColor = [UIColor colorWithRed:0.75 green:0.25 blue:0.38 alpha:1.0];
    title.font = [UIFont boldSystemFontOfSize:17];
    [self.menuView addSubview:title];

    UIButton *closeBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    closeBtn.frame = CGRectMake(w - 42, 14, 28, 28);
    [closeBtn setTitle:@"✕" forState:UIControlStateNormal];
    [closeBtn setTitleColor:[UIColor colorWithRed:0.75 green:0.40 blue:0.50 alpha:1.0] forState:UIControlStateNormal];
    closeBtn.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    [closeBtn addTarget:self action:@selector(toggleMenu) forControlEvents:UIControlEventTouchUpInside];
    [self.menuView addSubview:closeBtn];

    UIView *tabBar = [[UIView alloc] initWithFrame:CGRectMake(16, 52, w - 32, 38)];
    tabBar.backgroundColor = [UIColor colorWithRed:0.96 green:0.88 blue:0.90 alpha:0.8];
    tabBar.layer.cornerRadius = 12;
    [self.menuView addSubview:tabBar];

    CGFloat tabW = (w - 32) / 2.0;
    self.tabFeaturesBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    self.tabFeaturesBtn.frame = CGRectMake(0, 0, tabW, 38);
    [self.tabFeaturesBtn setTitle:@"✨ Tính năng" forState:UIControlStateNormal];
    self.tabFeaturesBtn.titleLabel.font = [UIFont systemFontOfSize:13.5 weight:UIFontWeightBold];
    [self.tabFeaturesBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.tabFeaturesBtn.backgroundColor = [UIColor colorWithRed:1.00 green:0.55 blue:0.65 alpha:1.0];
    self.tabFeaturesBtn.layer.cornerRadius = 12;
    [self.tabFeaturesBtn addTarget:self action:@selector(showFeaturesTab) forControlEvents:UIControlEventTouchUpInside];
    [tabBar addSubview:self.tabFeaturesBtn];

    self.tabInfoBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    self.tabInfoBtn.frame = CGRectMake(tabW, 0, tabW, 38);
    [self.tabInfoBtn setTitle:@"🌸 Thông tin" forState:UIControlStateNormal];
    self.tabInfoBtn.titleLabel.font = [UIFont systemFontOfSize:13.5 weight:UIFontWeightMedium];
    [self.tabInfoBtn setTitleColor:[UIColor colorWithRed:0.60 green:0.40 blue:0.45 alpha:1.0] forState:UIControlStateNormal];
    [self.tabInfoBtn addTarget:self action:@selector(showInfoTab) forControlEvents:UIControlEventTouchUpInside];
    [tabBar addSubview:self.tabInfoBtn];

    // ================== TAB 1: TÍNH NĂNG ==================
    self.featuresView = [[UIView alloc] initWithFrame:CGRectMake(16, 102, w - 32, h - 118)];
    self.featuresView.hidden = NO;
    [self.menuView addSubview:self.featuresView];

    UIView *autoRow = [[UIView alloc] initWithFrame:CGRectMake(0, 0, w - 32, 42)];
    autoRow.backgroundColor = [UIColor whiteColor];
    autoRow.layer.cornerRadius = 12;
    [self.featuresView addSubview:autoRow];

    UILabel *autoLbl = [[UILabel alloc] initWithFrame:CGRectMake(12, 0, 160, 42)];
    autoLbl.text = @"Auto nhập ảnh các lớp";
    autoLbl.textColor = [UIColor colorWithRed:0.35 green:0.20 blue:0.25 alpha:1.0];
    autoLbl.font = [UIFont systemFontOfSize:13.5 weight:UIFontWeightMedium];
    [autoRow addSubview:autoLbl];

    UISwitch *autoSwitch = [[UISwitch alloc] initWithFrame:CGRectMake((w - 32) - 62, 5, 51, 31)];
    autoSwitch.on = self.isAutoFillEnabled;
    autoSwitch.onTintColor = [UIColor colorWithRed:1.00 green:0.55 blue:0.65 alpha:1.0];
    [autoSwitch addTarget:self action:@selector(autoSwitchChanged:) forControlEvents:UIControlEventValueChanged];
    [autoRow addSubview:autoSwitch];

    NSArray *feats = @[@"Auto chia beat", @"Auto nhập code + ảnh phân cảnh", @"Auto nhập wall"];
    for (int i = 0; i < feats.count; i++) {
        UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
        btn.frame = CGRectMake(0, 52 + i * 46, w - 32, 40);
        btn.backgroundColor = [UIColor whiteColor];
        btn.layer.cornerRadius = 12;
        btn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
        btn.contentEdgeInsets = UIEdgeInsetsMake(0, 12, 0, 0);
        [btn setTitle:feats[i] forState:UIControlStateNormal];
        [btn setTitleColor:[UIColor colorWithRed:0.35 green:0.20 blue:0.25 alpha:1.0] forState:UIControlStateNormal];
        btn.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
        btn.tag = i;
        [btn addTarget:self action:@selector(featureTapped:) forControlEvents:UIControlEventTouchUpInside];
        [self.featuresView addSubview:btn];
    }

    UIButton *resetBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    resetBtn.frame = CGRectMake(0, 52 + 3 * 46 + 10, w - 32, 38);
    resetBtn.backgroundColor = [UIColor colorWithRed:1.00 green:0.85 blue:0.88 alpha:1.0];
    resetBtn.layer.cornerRadius = 12;
    [resetBtn setTitle:@"Đặt lại vị trí nút" forState:UIControlStateNormal];
    [resetBtn setTitleColor:[UIColor colorWithRed:0.85 green:0.30 blue:0.45 alpha:1.0] forState:UIControlStateNormal];
    resetBtn.titleLabel.font = [UIFont boldSystemFontOfSize:13];
    [resetBtn addTarget:self action:@selector(resetFloatingButton) forControlEvents:UIControlEventTouchUpInside];
    [self.featuresView addSubview:resetBtn];

    // ================== TAB 2: THÔNG TIN ==================
    self.infoView = [[UIView alloc] initWithFrame:CGRectMake(16, 102, w - 32, h - 118)];
    self.infoView.hidden = YES;
    [self.menuView addSubview:self.infoView];

    UIView *authorBox = [[UIView alloc] initWithFrame:CGRectMake(0, 0, w - 32, 54)];
    authorBox.backgroundColor = [UIColor whiteColor];
    authorBox.layer.cornerRadius = 14;
    [self.infoView addSubview:authorBox];

    UILabel *authorTitle = [[UILabel alloc] initWithFrame:CGRectMake(12, 8, w - 56, 18)];
    authorTitle.text = @"TÁC GIẢ";
    authorTitle.textColor = [UIColor colorWithRed:0.75 green:0.40 blue:0.50 alpha:1.0];
    authorTitle.font = [UIFont boldSystemFontOfSize:10];
    [authorBox addSubview:authorTitle];

    UILabel *authorName = [[UILabel alloc] initWithFrame:CGRectMake(12, 26, w - 56, 22)];
    authorName.text = @"Tool do tbao anh làm";
    authorName.textColor = [UIColor colorWithRed:0.25 green:0.15 blue:0.20 alpha:1.0];
    authorName.font = [UIFont systemFontOfSize:14 weight:UIFontWeightBold];
    [authorBox addSubview:authorName];

    UIView *phoneBox = [[UIView alloc] initWithFrame:CGRectMake(0, 64, w - 32, 58)];
    phoneBox.backgroundColor = [UIColor whiteColor];
    phoneBox.layer.cornerRadius = 14;
    [self.infoView addSubview:phoneBox];

    UILabel *phoneTitle = [[UILabel alloc] initWithFrame:CGRectMake(12, 8, w - 100, 18)];
    phoneTitle.text = @"LIÊN HỆ ĐẶT VDS QUA ZALO";
    phoneTitle.textColor = [UIColor colorWithRed:0.75 green:0.40 blue:0.50 alpha:1.0];
    phoneTitle.font = [UIFont boldSystemFontOfSize:10];
    [phoneBox addSubview:phoneTitle];

    UILabel *phoneNum = [[UILabel alloc] initWithFrame:CGRectMake(12, 26, w - 110, 24)];
    phoneNum.text = @"SĐT: 0793803558"; // 
    phoneNum.textColor = [UIColor colorWithRed:0.25 green:0.15 blue:0.20 alpha:1.0];
    phoneNum.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    [phoneBox addSubview:phoneNum];

    UIButton *copyPhoneBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    copyPhoneBtn.frame = CGRectMake((w - 32) - 62, 14, 52, 30);
    copyPhoneBtn.backgroundColor = [UIColor colorWithRed:1.00 green:0.90 blue:0.92 alpha:1.0];
    copyPhoneBtn.layer.cornerRadius = 8;
    [copyPhoneBtn setTitle:@"Sao chép" forState:UIControlStateNormal];
    [copyPhoneBtn setTitleColor:[UIColor colorWithRed:0.85 green:0.30 blue:0.45 alpha:1.0] forState:UIControlStateNormal];
    copyPhoneBtn.titleLabel.font = [UIFont boldSystemFontOfSize:10.5];
    [copyPhoneBtn addTarget:self action:@selector(copyPhone) forControlEvents:UIControlEventTouchUpInside];
    [phoneBox addSubview:copyPhoneBtn];

    UIView *tiktokBox = [[UIView alloc] initWithFrame:CGRectMake(0, 132, w - 32, 58)];
    tiktokBox.backgroundColor = [UIColor whiteColor];
    tiktokBox.layer.cornerRadius = 14;
    [self.infoView addSubview:tiktokBox];

    UILabel *tiktokTitle = [[UILabel alloc] initWithFrame:CGRectMake(12, 8, w - 100, 18)];
    tiktokTitle.text = @"TIKTOK";
    tiktokTitle.textColor = [UIColor colorWithRed:0.75 green:0.40 blue:0.50 alpha:1.0];
    tiktokTitle.font = [UIFont boldSystemFontOfSize:10];
    [tiktokBox addSubview:tiktokTitle];

    UILabel *tiktokId = [[UILabel alloc] initWithFrame:CGRectMake(12, 26, w - 110, 24)];
    tiktokId.text = @"@1.2.3.dje"; // 
    tiktokId.textColor = [UIColor colorWithRed:0.25 green:0.15 blue:0.20 alpha:1.0];
    tiktokId.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    [tiktokBox addSubview:tiktokId];

    UIButton *copyTikTokBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    copyTikTokBtn.frame = CGRectMake((w - 32) - 62, 14, 52, 30);
    copyTikTokBtn.backgroundColor = [UIColor colorWithRed:1.00 green:0.90 blue:0.92 alpha:1.0];
    copyTikTokBtn.layer.cornerRadius = 8;
    [copyTikTokBtn setTitle:@"Sao chép" forState:UIControlStateNormal];
    [copyTikTokBtn setTitleColor:[UIColor colorWithRed:0.85 green:0.30 blue:0.45 alpha:1.0] forState:UIControlStateNormal];
    copyTikTokBtn.titleLabel.font = [UIFont boldSystemFontOfSize:10.5];
    [copyTikTokBtn addTarget:self action:@selector(copyTikTok) forControlEvents:UIControlEventTouchUpInside];
    [tiktokBox addSubview:copyTikTokBtn];

    [window addSubview:self.menuView];
}

// Chuyển Tab
- (void)showFeaturesTab {
    self.featuresView.hidden = NO;
    self.infoView.hidden = YES;
    [self.tabFeaturesBtn setBackgroundColor:[UIColor colorWithRed:1.00 green:0.55 blue:0.65 alpha:1.0]];
    [self.tabFeaturesBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.tabFeaturesBtn.titleLabel.font = [UIFont systemFontOfSize:13.5 weight:UIFontWeightBold];

    [self.tabInfoBtn setBackgroundColor:[UIColor clearColor]];
    [self.tabInfoBtn setTitleColor:[UIColor colorWithRed:0.60 green:0.40 blue:0.45 alpha:1.0] forState:UIControlStateNormal];
    self.tabInfoBtn.titleLabel.font = [UIFont systemFontOfSize:13.5 weight:UIFontWeightMedium];
}

- (void)showInfoTab {
    self.featuresView.hidden = YES;
    self.infoView.hidden = NO;
    [self.tabInfoBtn setBackgroundColor:[UIColor colorWithRed:1.00 green:0.55 blue:0.65 alpha:1.0]];
    [self.tabInfoBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.tabInfoBtn.titleLabel.font = [UIFont systemFontOfSize:13.5 weight:UIFontWeightBold];

    [self.tabFeaturesBtn setBackgroundColor:[UIColor clearColor]];
    [self.tabFeaturesBtn setTitleColor:[UIColor colorWithRed:0.60 green:0.40 blue:0.45 alpha:1.0] forState:UIControlStateNormal];
    self.tabFeaturesBtn.titleLabel.font = [UIFont systemFontOfSize:13.5 weight:UIFontWeightMedium];
}

- (void)toggleMenu {
    self.menuView.hidden = !self.menuView.hidden;
    self.floatingBtn.alpha = self.menuView.hidden ? 0.65 : 1.0;
}

- (void)autoSwitchChanged:(UISwitch *)sender {
    self.isAutoFillEnabled = sender.isOn;
}

- (void)featureTapped:(UIButton *)sender {
    // Chờ gắn logic các hàm thật
}

- (void)resetFloatingButton {
    [UIView animateWithDuration:0.25 animations:^{
        self.floatingBtn.frame = CGRectMake(20, 250, 54, 54);
    }];
}

- (void)copyPhone {
    [UIPasteboard generalPasteboard].string = @"039xxxxxxx"; // Số phone của bạn
}

- (void)copyTikTok {
    [UIPasteboard generalPasteboard].string = @"@tbao_anh_vds"; // TikTok ID của bạn
}

@end

%ctor {
    [[VDSToolTbaoAnh shared] setup];
}
