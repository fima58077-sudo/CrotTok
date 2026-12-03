#import <UIKit/UIKit.h>

/// Нарисованный Крот 60x48: ходит, радуется, ест, спит
@interface CTMoleView : UIView
@property (nonatomic, assign) BOOL facingRight;
- (void)startWalking;
- (void)stopWalking;
- (void)happy;
- (void)eat;
- (void)setSleeping:(BOOL)sleeping;
/// Тема 0...9: цвет шерсти и аксессуар. Классическая тема = 0
- (void)applyTheme:(NSInteger)theme;
/// Прыжок на месте: n прыжков (1 или 2), высота в пунктах
- (void)jumpHeight:(CGFloat)h count:(NSInteger)n;
/// Сальто вперёд или назад
- (void)flip:(BOOL)forward;
/// Потягивание
- (void)stretch;
/// Танец: покачивание и подпрыгивания
- (void)dance;
@end
