#import "CTMole.h"

static CAShapeLayer *Oval(CGRect r, UIColor *c) {
    CAShapeLayer *l = [CAShapeLayer layer];
    l.path = [UIBezierPath bezierPathWithOvalInRect:r].CGPath;
    l.fillColor = c.CGColor;
    return l;
}


static CAShapeLayer *RingL(CGRect r, UIColor *c, CGFloat w) {
    CAShapeLayer *l = [CAShapeLayer layer];
    l.path = [UIBezierPath bezierPathWithOvalInRect:r].CGPath;
    l.fillColor = nil;
    l.strokeColor = c.CGColor;
    l.lineWidth = w;
    return l;
}

static CALayer *BoxL(CGRect r, UIColor *c, CGFloat radius) {
    CALayer *l = [CALayer layer];
    l.frame = r;
    l.backgroundColor = c.CGColor;
    l.cornerRadius = radius;
    return l;
}

@implementation CTMoleView {
    CALayer *_wrap;
    CAShapeLayer *_body, *_head, *_nose, *_eye, *_foot1, *_foot2, *_tail;
    UILabel *_zzz;
    BOOL _sleeping;
    BOOL _closed;
    NSInteger _theme;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:CGRectMake(0, 0, 60, 48)];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        _wrap = [CALayer layer];
        _wrap.frame = CGRectMake(0, 0, 60, 48);
        [self.layer addSublayer:_wrap];

        UIColor *fur = [UIColor colorWithRed:0.35 green:0.29 blue:0.32 alpha:1];
        UIColor *pink = [UIColor colorWithRed:1.0 green:0.56 blue:0.64 alpha:1];
        UIColor *paw = [UIColor colorWithRed:0.95 green:0.72 blue:0.66 alpha:1];

        _tail = Oval(CGRectMake(0, 24, 9, 5), fur);
        _foot1 = Oval(CGRectMake(12, 37, 13, 8), paw);
        _foot2 = Oval(CGRectMake(30, 37, 13, 8), paw);
        _body = Oval(CGRectMake(4, 12, 40, 30), fur);
        _head = Oval(CGRectMake(30, 8, 26, 24), fur);
        _nose = Oval(CGRectMake(50, 17, 9, 8), pink);
        _eye = [CAShapeLayer layer];
        [self openEye];
        for (CALayer *l in @[_tail, _foot1, _foot2, _body, _head, _nose, _eye]) [_wrap addSublayer:l];

        _zzz = [UILabel new];
        _zzz.text = @"💤";
        _zzz.font = [UIFont systemFontOfSize:14];
        _zzz.frame = CGRectMake(40, -12, 20, 18);
        _zzz.alpha = 0;
        [self addSubview:_zzz];
        _facingRight = YES;
    }
    return self;
}

- (void)openEye {
    _closed = NO;
    _eye.path = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(41.5, 14.5, 4, 4)].CGPath;
    _eye.fillColor = [UIColor blackColor].CGColor;
    _eye.strokeColor = nil;
}

- (void)closeEye {
    _closed = YES;
    UIBezierPath *p = [UIBezierPath bezierPath];
    [p moveToPoint:CGPointMake(40, 17.5)];
    [p addQuadCurveToPoint:CGPointMake(46, 17.5) controlPoint:CGPointMake(43, 12.5)];
    _eye.path = p.CGPath;
    _eye.fillColor = nil;
    _eye.strokeColor = [UIColor blackColor].CGColor;
    _eye.lineWidth = 1.6;
    _eye.lineCap = kCALineCapRound;
}

- (void)setFacingRight:(BOOL)right {
    _facingRight = right;
    _wrap.transform = right ? CATransform3DIdentity : CATransform3DMakeScale(-1, 1, 1);
}

- (CABasicAnimation *)anim:(NSString *)path from:(double)a to:(double)b dur:(double)d {
    CABasicAnimation *x = [CABasicAnimation animationWithKeyPath:path];
    x.fromValue = @(a);
    x.toValue = @(b);
    x.duration = d;
    x.autoreverses = YES;
    x.repeatCount = HUGE_VALF;
    x.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
    return x;
}

- (void)startWalking {
    if (_sleeping) return;
    [_foot1 addAnimation:[self anim:@"transform.translation.x" from:-3 to:3 dur:0.2] forKey:@"walk"];
    [_foot2 addAnimation:[self anim:@"transform.translation.x" from:3 to:-3 dur:0.2] forKey:@"walk"];
    for (CALayer *l in @[_body, _head, _nose, _eye]) {
        [l addAnimation:[self anim:@"transform.translation.y" from:0 to:-1.5 dur:0.2] forKey:@"walk"];
    }
}

- (void)stopWalking {
    for (CALayer *l in @[_foot1, _foot2, _body, _head, _nose, _eye]) [l removeAnimationForKey:@"walk"];
}

- (void)happy {
    [self closeEye];
    CAKeyframeAnimation *rot = [CAKeyframeAnimation animationWithKeyPath:@"transform.rotation.z"];
    rot.values = @[@0, @(-0.14), @0.14, @(-0.14), @0.14, @0];
    rot.duration = 0.8;
    [_wrap addAnimation:rot forKey:@"happy"];
    CAKeyframeAnimation *pulse = [CAKeyframeAnimation animationWithKeyPath:@"transform.translation.y"];
    pulse.values = @[@0, @(-6), @0, @(-4), @0];
    pulse.duration = 0.8;
    [_wrap addAnimation:pulse forKey:@"jump"];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        if (!self->_sleeping) [self openEye];
    });
}

- (void)eat {
    UILabel *cookie = [UILabel new];
    cookie.text = @"🍪";
    cookie.font = [UIFont systemFontOfSize:16];
    [cookie sizeToFit];
    cookie.center = CGPointMake(_facingRight ? 58 : 2, 22);
    [self addSubview:cookie];
    [UIView animateWithDuration:0.9 animations:^{
        cookie.transform = CGAffineTransformMakeScale(0.2, 0.2);
        cookie.alpha = 0;
        cookie.center = CGPointMake(self->_facingRight ? 50 : 10, 24);
    } completion:^(BOOL f) { [cookie removeFromSuperview]; }];

    CAKeyframeAnimation *chew = [CAKeyframeAnimation animationWithKeyPath:@"transform.translation.y"];
    chew.values = @[@0, @2, @0, @2, @0, @2, @0];
    chew.duration = 0.9;
    for (CALayer *l in @[_head, _nose, _eye]) [l addAnimation:chew forKey:@"chew"];
    [self happy];
}

- (void)setSleeping:(BOOL)sleeping {
    if (_sleeping == sleeping) return;
    _sleeping = sleeping;
    if (sleeping) {
        [self stopWalking];
        [self closeEye];
        [UIView animateWithDuration:1.2 delay:0 options:UIViewAnimationOptionRepeat | UIViewAnimationOptionAutoreverse animations:^{
            self->_zzz.alpha = 1;
            self->_zzz.transform = CGAffineTransformMakeTranslation(0, -5);
        } completion:nil];
    } else {
        [_zzz.layer removeAllAnimations];
        _zzz.alpha = 0;
        _zzz.transform = CGAffineTransformIdentity;
        [self openEye];
    }
}

#pragma mark - Темы

static const unsigned int kFur[10] = {
    0x5A4A52, 0xEAF6FF, 0xD9EEFF, 0xFFD08A, 0x3D3B8E,
    0x20F0FF, 0x9B6BFF, 0xFFD700, 0xC8F8FF, 0x5A4A52
};

- (CALayer *)accessoryForTheme:(NSInteger)t {
    CALayer *box = [CALayer layer];
    box.name = @"acc";
    box.frame = CGRectMake(0, 0, 60, 48);
    switch (t) {
        case 1: {
            [box addSublayer:BoxL(CGRectMake(14, 28, 22, 6), [UIColor colorWithRed:0.84 green:0.15 blue:0.2 alpha:1], 3)];
            break;
        }
        case 2: {
            CAShapeLayer *hat = [CAShapeLayer layer];
            UIBezierPath *p = [UIBezierPath bezierPath];
            [p moveToPoint:CGPointMake(30, 12)];
            [p addLineToPoint:CGPointMake(56, 12)];
            [p addLineToPoint:CGPointMake(48, -2)];
            [p closePath];
            hat.path = p.CGPath;
            hat.fillColor = [UIColor colorWithRed:0.85 green:0.12 blue:0.15 alpha:1].CGColor;
            [box addSublayer:hat];
            [box addSublayer:BoxL(CGRectMake(28, 10, 30, 5), [UIColor whiteColor], 2.5)];
            break;
        }
        case 3: {
            UIColor *d = [UIColor colorWithWhite:0.1 alpha:1];
            [box addSublayer:BoxL(CGRectMake(38, 13, 9, 6), d, 3)];
            [box addSublayer:BoxL(CGRectMake(49, 13, 9, 6), d, 3)];
            [box addSublayer:BoxL(CGRectMake(47, 15, 2, 1.5), d, 0.5)];
            break;
        }
        case 4: {
            [box addSublayer:RingL(CGRectMake(34, -1, 20, 6), [UIColor colorWithRed:1 green:0.84 blue:0.3 alpha:1], 2.5)];
            break;
        }
        case 6: {
            UIColor *pink = [UIColor colorWithRed:1 green:0.4 blue:0.7 alpha:1];
            [box addSublayer:BoxL(CGRectMake(43, 4, 5, 5), pink, 0)];
            [box addSublayer:BoxL(CGRectMake(52, 4, 5, 5), pink, 0)];
            break;
        }
        case 7: {
            [box addSublayer:RingL(CGRectMake(-2, -2, 64, 52), [UIColor colorWithWhite:1 alpha:0.6], 1.5)];
            break;
        }
        case 9: {
            UIColor *d = [UIColor colorWithWhite:0.1 alpha:1];
            [box addSublayer:RingL(CGRectMake(37, 12, 10, 10), d, 1.2)];
            [box addSublayer:RingL(CGRectMake(49, 12, 10, 10), d, 1.2)];
            break;
        }
        default:
            break;
    }
    return box;
}

- (void)applyTheme:(NSInteger)theme {
    if (theme < 0 || theme > 9) theme = 0;
    unsigned int f = kFur[theme];
    UIColor *c = [UIColor colorWithRed:((f >> 16) & 0xFF) / 255.0 green:((f >> 8) & 0xFF) / 255.0 blue:(f & 0xFF) / 255.0 alpha:1];
    _body.fillColor = c.CGColor;
    _head.fillColor = c.CGColor;
    _tail.fillColor = c.CGColor;
    _wrap.opacity = (theme == 8) ? 0.55f : 1.0f;
    if (theme == 4 || theme == 5) {
        _wrap.shadowColor = c.CGColor;
        _wrap.shadowOpacity = 0.9f;
        _wrap.shadowRadius = 6;
        _wrap.shadowOffset = CGSizeZero;
    } else {
        _wrap.shadowOpacity = 0;
    }
    for (CALayer *l in [_wrap.sublayers copy]) {
        if ([l.name isEqualToString:@"acc"]) [l removeFromSuperlayer];
    }
    [_wrap addSublayer:[self accessoryForTheme:theme]];
    _theme = theme;
}

#pragma mark - Движения

- (void)jumpHeight:(CGFloat)h count:(NSInteger)n {
    if (_sleeping) return;
    if (n < 1) n = 1;
    if (n > 2) n = 2;
    NSMutableArray *values = [NSMutableArray arrayWithObject:@0];
    for (NSInteger i = 0; i < n; i++) {
        CGFloat amp = (i == 0) ? -h : -h * 0.7;
        [values addObject:@(amp)];
        [values addObject:@0];
    }
    NSMutableArray *times = [NSMutableArray array];
    NSUInteger count = values.count;
    for (NSUInteger i = 0; i < count; i++) {
        [times addObject:@((double)i / (double)(count - 1))];
    }
    CAKeyframeAnimation *a = [CAKeyframeAnimation animationWithKeyPath:@"transform.translation.y"];
    a.values = values;
    a.keyTimes = times;
    a.duration = 0.4 * n + 0.2;
    [_wrap addAnimation:a forKey:@"jump"];
}

- (void)flip:(BOOL)forward {
    if (_sleeping) return;
    CABasicAnimation *a = [CABasicAnimation animationWithKeyPath:@"transform.rotation.z"];
    a.fromValue = @0;
    a.toValue = @((forward ? 1.0 : -1.0) * 2.0 * M_PI);
    a.duration = 0.7;
    a.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
    [_wrap addAnimation:a forKey:@"flip"];
}

- (void)stretch {
    if (_sleeping) return;
    CAKeyframeAnimation *a = [CAKeyframeAnimation animationWithKeyPath:@"transform.scale.y"];
    a.values = @[@1.0, @1.15, @0.95, @1.0];
    a.keyTimes = @[@0, @0.5, @0.8, @1];
    a.duration = 0.6;
    [_wrap addAnimation:a forKey:@"stretch"];
}

- (void)dance {
    if (_sleeping) return;
    CAKeyframeAnimation *rot = [CAKeyframeAnimation animationWithKeyPath:@"transform.rotation.z"];
    rot.values = @[@0, @(-0.12), @0.12, @(-0.12), @0.12, @0];
    rot.duration = 1.6;
    rot.repeatCount = 2;
    [_wrap addAnimation:rot forKey:@"dance"];
    CAKeyframeAnimation *bob = [CAKeyframeAnimation animationWithKeyPath:@"transform.translation.y"];
    bob.values = @[@0, @(-3), @0, @(-3), @0];
    bob.duration = 1.6;
    bob.repeatCount = 2;
    [_wrap addAnimation:bob forKey:@"danceBob"];
}

@end
