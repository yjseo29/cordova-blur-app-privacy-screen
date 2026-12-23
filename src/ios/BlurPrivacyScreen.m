#import "BlurPrivacyScreen.h"

// 예전에는 AppDelegate 카테고리로 applicationWillResignActive: 등을 받았는데, cordova-ios 8 은 UIScene 방식이라
// iOS 가 AppDelegate 의 그 콜백들을 부르지 않는다(컴파일은 되고 화면만 안 가려진다).
// UIApplication 알림은 씬 방식에서도 그대로 오므로 플러그인이 직접 구독한다. cordova-ios 7 에서도 같은 코드로 동작한다.
@interface BlurPrivacyScreen ()

@property (nonatomic, strong) UIVisualEffectView *blurView;

@end

@implementation BlurPrivacyScreen

- (void)pluginInitialize {
    self.isSecured = NO;

    NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
    [center addObserver:self selector:@selector(showBlur) name:UIApplicationWillResignActiveNotification object:nil];
    [center addObserver:self selector:@selector(hideBlur) name:UIApplicationDidBecomeActiveNotification object:nil];
    [center addObserver:self selector:@selector(hideBlur) name:UIApplicationWillEnterForegroundNotification object:nil];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)setSecuredStatus:(CDVInvokedUrlCommand*)command {
    self.isSecured = [[command.arguments objectAtIndex:0] boolValue];
}

// 전체 화면 모달(광고 등)이 떠 있으면 웹뷰가 창에서 빠져 있을 수 있어, 그때는 연결된 씬에서 키 윈도우를 찾는다.
- (UIWindow *)targetWindow {
    UIWindow *window = self.webView.window;
    if (window != nil) {
        return window;
    }

    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) {
            continue;
        }
        for (UIWindow *candidate in ((UIWindowScene *)scene).windows) {
            if (candidate.isKeyWindow) {
                return candidate;
            }
        }
    }
    return nil;
}

- (void)showBlur {
    if (!self.isSecured || self.blurView != nil) {
        return;
    }

    UIWindow *window = [self targetWindow];
    if (window == nil) {
        return;
    }

    UIVisualEffectView *blurView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleLight]];
    blurView.frame = window.bounds;
    blurView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    blurView.alpha = 0;
    [window addSubview:blurView];
    self.blurView = blurView;

    [UIView animateWithDuration:0.3 animations:^{
        blurView.alpha = 1;
    }];
}

- (void)hideBlur {
    UIVisualEffectView *blurView = self.blurView;
    if (blurView == nil) {
        return;
    }
    self.blurView = nil;

    [UIView animateWithDuration:0.3 animations:^{
        blurView.alpha = 0;
    } completion:^(BOOL finished) {
        [blurView removeFromSuperview];
    }];
}

@end
