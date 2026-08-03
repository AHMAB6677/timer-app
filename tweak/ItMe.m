//
//  ItMe.m — a tiny iOS tweak dylib.
//  When injected into an app it shows a floating "What's up? It's me" panel
//  that can be closed, minimized (to a draggable 👋 bubble) and dragged around.
//  Compiled for arm64 iOS with Xcode's clang on the GitHub Actions runner.
//
#import <UIKit/UIKit.h>

@interface ItMeView : NSObject
@end

@implementation ItMeView

static UIWindow *g_win;
static UIView *g_card;
static UIButton *g_bubble;
static BOOL g_minimized;

+ (ItMeView *)shared {
    static ItMeView *s;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ s = [ItMeView new]; });
    return s;
}

static UIWindow *itme_window(void) {
    UIWindow *w = nil;
    if (@available(iOS 13.0, *)) {
        for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
            if ([scene isKindOfClass:UIWindowScene.class]) {
                w = [[UIWindow alloc] initWithWindowScene:(UIWindowScene *)scene];
                break;
            }
        }
    }
    if (!w) {
        w = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    }
    w.windowLevel = 2000.0; // above alerts
    w.hidden = NO;
    return w;
}

- (void)itmeLayout {
    CGRect sb = UIScreen.mainScreen.bounds;
    if (g_minimized) {
        g_bubble.frame = CGRectMake(sb.size.width - 76, 64, 56, 56);
        g_bubble.layer.cornerRadius = 28;
    } else {
        g_card.frame = CGRectMake(sb.size.width - 256, 60, 240, 178);
    }
}

- (void)itmeBuild {
    g_win = itme_window();
    ItMeView *me = [ItMeView shared];

    UIView *card = [[UIView alloc] initWithFrame:CGRectZero];
    card.backgroundColor = [UIColor colorWithWhite:0.10 alpha:0.94];
    card.layer.cornerRadius = 18;
    card.layer.masksToBounds = YES;
    card.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.18].CGColor;
    card.layer.borderWidth = 1;

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(16, 14, 208, 26)];
    title.text = @"What's up?";
    title.font = [UIFont boldSystemFontOfSize:20];
    title.textColor = UIColor.whiteColor;

    UILabel *msg = [[UILabel alloc] initWithFrame:CGRectMake(16, 46, 208, 48)];
    msg.text = @"It's me 👋\nAll good. You can minimize or close me.";
    msg.font = [UIFont systemFontOfSize:13];
    msg.textColor = [UIColor colorWithWhite:0.85 alpha:1];
    msg.numberOfLines = 2;

    UIButton *mini = [UIButton buttonWithType:UIButtonTypeSystem];
    mini.frame = CGRectMake(16, 122, 96, 40);
    [mini setTitle:@"Minimize" forState:UIControlStateNormal];
    mini.titleLabel.font = [UIFont boldSystemFontOfSize:14];
    [mini setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    mini.backgroundColor = [UIColor colorWithWhite:1 alpha:0.16];
    mini.layer.cornerRadius = 12;
    [mini addTarget:me action:@selector(itmeMinimize) forControlEvents:UIControlEventTouchUpInside];

    UIButton *close = [UIButton buttonWithType:UIButtonTypeSystem];
    close.frame = CGRectMake(124, 122, 100, 40);
    [close setTitle:@"Close" forState:UIControlStateNormal];
    close.titleLabel.font = [UIFont boldSystemFontOfSize:14];
    [close setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    close.backgroundColor = [UIColor colorWithRed:0.85 green:0.25 blue:0.25 alpha:1];
    close.layer.cornerRadius = 12;
    [close addTarget:me action:@selector(itmeClose) forControlEvents:UIControlEventTouchUpInside];

    [card addSubview:title];
    [card addSubview:msg];
    [card addSubview:mini];
    [card addSubview:close];

    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:me action:@selector(itmeDrag:)];
    [card addGestureRecognizer:pan];

    UIButton *bubble = [UIButton buttonWithType:UIButtonTypeSystem];
    bubble.backgroundColor = [UIColor colorWithRed:1 green:0.42 blue:0.12 alpha:1];
    bubble.layer.cornerRadius = 28;
    bubble.layer.shadowColor = UIColor.blackColor.CGColor;
    bubble.layer.shadowOpacity = 0.4;
    bubble.layer.shadowRadius = 8;
    bubble.layer.shadowOffset = CGSizeZero;
    [bubble setTitle:@"👋" forState:UIControlStateNormal];
    bubble.titleLabel.font = [UIFont systemFontOfSize:26];
    bubble.hidden = YES;
    [bubble addTarget:me action:@selector(itmeExpand) forControlEvents:UIControlEventTouchUpInside];
    UIPanGestureRecognizer *panB = [[UIPanGestureRecognizer alloc] initWithTarget:me action:@selector(itmeDragBubble:)];
    [bubble addGestureRecognizer:panB];

    g_card = card;
    g_bubble = bubble;
    [g_win addSubview:card];
    [g_win addSubview:bubble];
    g_minimized = NO;
    [me itmeLayout];
}

- (void)itmeMinimize {
    g_minimized = YES;
    g_card.hidden = YES;
    g_bubble.hidden = NO;
    [self itmeLayout];
}

- (void)itmeExpand {
    g_minimized = NO;
    g_bubble.hidden = YES;
    g_card.hidden = NO;
    [self itmeLayout];
}

- (void)itmeClose {
    g_win.hidden = YES;
    g_win = nil;
    g_card = nil;
    g_bubble = nil;
}

- (void)itmeDrag:(UIPanGestureRecognizer *)g {
    CGPoint t = [g translationInView:g_win];
    g_card.center = CGPointMake(g_card.center.x + t.x, g_card.center.y + t.y);
    [g setTranslation:CGPointZero inView:g_win];
}

- (void)itmeDragBubble:(UIPanGestureRecognizer *)g {
    CGPoint t = [g translationInView:g_win];
    g_bubble.center = CGPointMake(g_bubble.center.x + t.x, g_bubble.center.y + t.y);
    [g setTranslation:CGPointZero inView:g_win];
}

@end

__attribute__((constructor))
static void ItMeInit(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.2 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        @try {
            if (!NSClassFromString(@"UIApplication")) return;
            NSString *pkg = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundlePackageType"];
            if (![pkg isEqualToString:@"APPL"]) return; // only inject into real apps, skip daemons
            [[ItMeView shared] itmeBuild];
        } @catch (NSException *e) { }
    });
}
