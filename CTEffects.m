#import "CTEffects.h"
#import "CTConfig.h"

static NSString *const kGarland = @"ct_fx_garland";
static NSString *const kSnow = @"ct_fx_snow";

#pragma mark - Гирлянда: провод с провисанием и лампочки, которые медленно меняют цвет

static CAShapeLayer *GarlandWire(CGRect b) {
    UIBezierPath *p = [UIBezierPath bezierPath];
    CGFloat sag = 14;
    [p moveToPoint:CGPointMake(-4, 22)];
    [p addQuadCurveToPoint:CGPointMake(b.size.width + 4, 22)
              controlPoint:CGPointMake(b.size.width / 2, 22 + sag * 2)];
    CAShapeLayer *l = [CAShapeLayer layer];
    l.frame = CGRectMake(0, 0, b.size.width, 60);
    l.path = p.CGPath;
    l.strokeColor = [UIColor colorWithWhite:0.2 alpha:0.7].CGColor;
    l.fillColor = nil;
    l.lineWidth = 1.5;
    return l;
}

static CALayer *GarlandBulb(CGFloat x, CGFloat y, NSInteger idx) {
    CALayer *bulb = [CALayer layer];
    bulb.frame = CGRectMake(x - 5, y, 10, 13);
    bulb.cornerRadius = 5;
    NSArray *palette = @[
        (__bridge id)[UIColor colorWithRed:1.0 green:0.35 blue:0.35 alpha:1].CGColor,
        (__bridge id)[UIColor colorWithRed:1.0 green:0.85 blue:0.35 alpha:1].CGColor,
        (__bridge id)[UIColor colorWithRed:0.45 green:0.9 blue:0.55 alpha:1].CGColor,
        (__bridge id)[UIColor colorWithRed:0.45 green:0.7 blue:1.0 alpha:1].CGColor
    ];
    bulb.backgroundColor = (__bridge CGColorRef)palette[idx % palette.count];
    // Медленная смена цвета (раз в 2–3 секунды), без мигания
    CAKeyframeAnimation *a = [CAKeyframeAnimation animationWithKeyPath:@"opacity"];
    a.values = @[@1.0, @0.55, @1.0];
    a.keyTimes = @[@0, @0.5, @1];
    a.duration = 2.4 + (idx % 3) * 0.4;
    a.repeatCount = HUGE_VALF;
    a.beginTime = CACurrentMediaTime() + idx * 0.13;
    [bulb addAnimation:a forKey:@"glow"];
    return bulb;
}

static void AddGarland(CALayer *host, CGFloat width) {
    CALayer *container = [CALayer layer];
    container.name = kGarland;
    container.frame = CGRectMake(0, 0, width, 60);
    [container addSublayer:GarlandWire(CGRectMake(0, 0, width, 60))];
    NSInteger n = (NSInteger)(width / 26);
    for (NSInteger i = 0; i < n; i++) {
        CGFloat t = (i + 0.5) / n;
        CGFloat x = t * width;
        // Точка на квадратичной кривой, совпадающая с проводом
        CGFloat y = 22 * (1 - t) * (1 - t) + 2 * (1 - t) * t * (22 + 28) + t * t * 22;
        [container addSublayer:GarlandBulb(x, y, i)];
    }
    [host addSublayer:container];
}

#pragma mark - Снег: мягкие частицы
static UIImage *DotImage(void) {
    static UIImage *img;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        UIGraphicsBeginImageContextWithOptions(CGSizeMake(16, 16), NO, 0);
        [[UIColor whiteColor] setFill];
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(0, 0, 16, 16)] fill];
        img = UIGraphicsGetImageFromCurrentImageContext();
        UIGraphicsEndImageContext();
    });
    return img;
}


static void AddSnow(CALayer *host, CGRect bounds) {
    CAEmitterLayer *e = [CAEmitterLayer layer];
    e.name = kSnow;
    e.emitterPosition = CGPointMake(bounds.size.width / 2, -10);
    e.emitterSize = CGSizeMake(bounds.size.width, 1);
    e.emitterShape = kCAEmitterLayerLine;
    e.renderMode = kCAEmitterLayerOldestFirst;

    CAEmitterCell *flake = [CAEmitterCell emitterCell];
    flake.contents = (__bridge id)DotImage().CGImage;
    flake.birthRate = 4;             // мало, спокойно
    flake.lifetime = 14;
    flake.velocity = 40;
    flake.velocityRange = 20;
    flake.yAcceleration = 12;        // медленное падение
    flake.emissionRange = M_PI / 8;
    flake.scale = 0.06;
    flake.scaleRange = 0.03;
    flake.alphaSpeed = -0.05;
    flake.color = [UIColor colorWithWhite:1 alpha:0.85].CGColor;
    e.emitterCells = @[flake];
    [host addSublayer:e];
}

#pragma mark - Управление

@implementation CTEffects

+ (void)refreshOn:(UIView *)rootView {
    if (!rootView) return;
    CALayer *host = rootView.layer;
    CGFloat w = rootView.bounds.size.width;

    for (NSString *name in @[kGarland, kSnow]) {
        for (CALayer *l in [host.sublayers copy]) {
            if ([l.name isEqualToString:name]) [l removeFromSuperlayer];
        }
    }

    if (CTBool(@"fx_garland", NO)) {
        AddGarland(host, w);
    }
    if (CTBool(@"fx_snow", NO)) {
        AddSnow(host, rootView.bounds);
    }
}

@end
