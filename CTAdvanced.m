#import "CTAdvanced.h"
#import "CTConfig.h"

static NSDictionary *CTPortableSettings(void) {
    NSMutableDictionary *out = [NSMutableDictionary dictionary];
    NSDictionary *all = [[NSUserDefaults standardUserDefaults] dictionaryRepresentation];
    [all enumerateKeysAndObjectsUsingBlock:^(NSString *key, id value, BOOL *stop) {
        if ([key hasPrefix:@"crot."] && value) out[key] = value;
    }];
    return out;
}

void CTExportSettings(UIViewController *host) {
    NSDictionary *payload = @{@"format": @1, @"app": @"CrotTok", @"settings": CTPortableSettings()};
    NSData *data = [NSJSONSerialization dataWithJSONObject:payload options:NSJSONWritingPrettyPrinted error:nil];
    NSString *json = data ? [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding] : nil;
    if (!json.length) return;
    [UIPasteboard generalPasteboard].string = json;
    UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Настройки экспортированы" message:@"JSON скопирован в буфер обмена. Сохрани его в заметках или файле." preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [host presentViewController:a animated:YES completion:nil];
}

void CTImportSettings(UIViewController *host) {
    NSString *json = [UIPasteboard generalPasteboard].string ?: @"";
    NSData *data = [json dataUsingEncoding:NSUTF8StringEncoding];
    id obj = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
    NSDictionary *settings = [obj isKindOfClass:NSDictionary.class] ? obj[@"settings"] : nil;
    if (![settings isKindOfClass:NSDictionary.class] || ![obj[@"app"] isEqual:@"CrotTok"]) {
        UIAlertController *bad = [UIAlertController alertControllerWithTitle:@"Импорт не выполнен" message:@"В буфере обмена не найден корректный JSON-экспорт CrotTok." preferredStyle:UIAlertControllerStyleAlert];
        [bad addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        [host presentViewController:bad animated:YES completion:nil];
        return;
    }
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    [settings enumerateKeysAndObjectsUsingBlock:^(id key, id value, BOOL *stop) {
        if ([key isKindOfClass:NSString.class] && [key hasPrefix:@"crot."] && value) [defaults setObject:value forKey:key];
    }];
    [defaults synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:CTChanged object:nil];
    UIAlertController *ok = [UIAlertController alertControllerWithTitle:@"Импорт готов" message:@"Настройки восстановлены. Некоторые изменения TikTok могут примениться после перезапуска приложения." preferredStyle:UIAlertControllerStyleAlert];
    [ok addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [host presentViewController:ok animated:YES completion:nil];
}
