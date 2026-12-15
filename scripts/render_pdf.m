#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>
#import <CoreGraphics/CoreGraphics.h>
#import <CoreText/CoreText.h>

static const CGFloat PW = 595.28, PH = 841.89, LM = 62, RM = 48, TOP = 62, BOTTOM = 55;
static CGContextRef ctx;
static CGFloat y;
static NSInteger pageNo;

static void beginPage(void) {
    CGPDFContextBeginPage(ctx, NULL);
    pageNo++;
    y = PH - TOP;
}
static void endPage(void) {
    CTFontRef font = CTFontCreateWithName(CFSTR("TimesNewRomanPSMT"), 9, NULL);
    NSDictionary *attrs = @{(__bridge NSString *)kCTFontAttributeName: (__bridge id)font};
    NSAttributedString *s = [[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"%ld", (long)pageNo] attributes:attrs];
    CTLineRef line = CTLineCreateWithAttributedString((__bridge CFAttributedStringRef)s);
    CGContextSetTextPosition(ctx, PW - RM - 12, 27);
    CTLineDraw(line, ctx);
    CFRelease(line); CFRelease(font);
    CGPDFContextEndPage(ctx);
}
static void need(CGFloat height) {
    if (y - height < BOTTOM) { endPage(); beginPage(); }
}
static CGFloat textHeight(NSString *value, CGFloat width, NSString *fontName, CGFloat size, CGFloat leading) {
    CTFontRef font = CTFontCreateWithName((__bridge CFStringRef)fontName, size, NULL);
    NSMutableParagraphStyle *ps = [NSMutableParagraphStyle new];
    ps.lineSpacing = leading - size;
    NSDictionary *attrs = @{(__bridge NSString *)kCTFontAttributeName: (__bridge id)font,
                            NSParagraphStyleAttributeName: ps};
    NSAttributedString *s = [[NSAttributedString alloc] initWithString:value attributes:attrs];
    CTFramesetterRef fs = CTFramesetterCreateWithAttributedString((__bridge CFAttributedStringRef)s);
    CGSize sz = CTFramesetterSuggestFrameSizeWithConstraints(fs, CFRangeMake(0, 0), NULL, CGSizeMake(width, 10000), NULL);
    CFRelease(fs); CFRelease(font);
    return ceil(sz.height) + 3;
}
static void drawText(NSString *value, CGFloat x, CGFloat width, CGFloat size, CGFloat leading, NSString *fontName, CGFloat gap) {
    CGFloat h = textHeight(value, width, fontName, size, leading);
    need(h + gap);
    CTFontRef font = CTFontCreateWithName((__bridge CFStringRef)fontName, size, NULL);
    NSMutableParagraphStyle *ps = [NSMutableParagraphStyle new];
    ps.lineSpacing = leading - size;
    NSDictionary *attrs = @{(__bridge NSString *)kCTFontAttributeName: (__bridge id)font,
                            NSParagraphStyleAttributeName: ps};
    NSAttributedString *s = [[NSAttributedString alloc] initWithString:value attributes:attrs];
    CTFramesetterRef fs = CTFramesetterCreateWithAttributedString((__bridge CFAttributedStringRef)s);
    CGPathRef path = CGPathCreateWithRect(CGRectMake(x, y - h, width, h), NULL);
    CTFrameRef frame = CTFramesetterCreateFrame(fs, CFRangeMake(0, 0), path, NULL);
    CTFrameDraw(frame, ctx);
    y -= h + gap;
    CFRelease(frame); CFRelease(path); CFRelease(fs); CFRelease(font);
}
static void drawTable(NSArray *rows) {
    CGFloat widths[] = {101, 75, 120, 189};
    for (NSUInteger i = 0; i < rows.count; i++) {
        NSArray *cells = rows[i];
        CGFloat h = 22;
        for (int j = 0; j < 4; j++) h = MAX(h, textHeight(cells[j], widths[j] - 8, @"TimesNewRomanPSMT", 8.5, 11) + 8);
        need(h);
        CGFloat x = LM;
        CGContextSetRGBStrokeColor(ctx, .68, .68, .68, 1);
        for (int j = 0; j < 4; j++) {
            CGContextStrokeRect(ctx, CGRectMake(x, y - h, widths[j], h));
            CGFloat savedY = y;
            y -= 4;
            drawText(cells[j], x + 4, widths[j] - 8, 8.5, 11, i == 0 ? @"TimesNewRomanPS-BoldMT" : @"TimesNewRomanPSMT", 0);
            y = savedY;
            x += widths[j];
        }
        y -= h;
    }
    y -= 12;
}
static void drawDiagram(void) {
    need(310);
    CGFloat base = y - 280;
    NSDictionary *boxes = @{ @"account": @[@0,@175], @"pet": @[@260,@175], @"swipe": @[@0,@15], @"meeting": @[@260,@15] };
    NSDictionary *fields = @{ @"account": @[@"PK account_id",@"UQ email",@"first_name, last_name",@"bio, is_active, created_at"],
                              @"pet": @[@"PK pet_id; FK account_id",@"name, species, age_months",@"bio, is_active, created_at"],
                              @"swipe": @[@"PK swipe_id",@"FK account_id, pet_id",@"UQ (account_id, pet_id)",@"direction, created_at"],
                              @"meeting": @[@"PK meeting_id",@"FK account_id, pet_id",@"period, status, location",@"notes, created_at"] };
    CGContextSetRGBStrokeColor(ctx, .18, .24, .33, 1);
    for (NSString *name in @[@"account",@"pet",@"swipe",@"meeting"]) {
        NSArray *xy = boxes[name]; CGFloat x=LM+[xy[0] doubleValue], b=base+[xy[1] doubleValue];
        CGContextStrokeRect(ctx, CGRectMake(x,b,225,96));
        CGFloat savedY=y; y=b+81;
        drawText(name,x+8,205,10,12,@"TimesNewRomanPS-BoldMT",0);
        y=b+66;
        for (NSString *field in fields[name]) drawText(field,x+8,205,8.5,10,@"TimesNewRomanPSMT",1);
        y=savedY;
    }
    CGContextSetLineWidth(ctx, 1);
    CGFloat lines[][4] = {{LM+225,base+222,LM+260,base+222}, {LM+112,base+175,LM+112,base+111}, {LM+372,base+175,LM+372,base+111}, {LM+210,base+175,LM+310,base+111}};
    for (int i=0;i<4;i++){ CGContextMoveToPoint(ctx,lines[i][0],lines[i][1]); CGContextAddLineToPoint(ctx,lines[i][2],lines[i][3]); CGContextStrokePath(ctx); }
    y = base - 4;
    drawText(@"Связь account → pet — 1:N; account ↔ pet через swipe — M:N. Таблица meeting хранит записи на знакомство с животными.", LM, PW-LM-RM, 9, 12, @"TimesNewRomanPSMT", 10);
}
int main(int argc, const char *argv[]) { @autoreleasepool {
    if (argc != 3) return 2;
    NSData *data = [NSData dataWithContentsOfFile:[NSString stringWithUTF8String:argv[1]]];
    NSArray *blocks = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
    NSURL *url = [NSURL fileURLWithPath:[NSString stringWithUTF8String:argv[2]]];
    CGRect box = CGRectMake(0,0,PW,PH);
    ctx = CGPDFContextCreateWithURL((__bridge CFURLRef)url,&box,NULL);
    beginPage();
    for (NSDictionary *b in blocks) {
        NSString *kind=b[@"kind"], *value=b[@"text"] ?: @"";
        if ([kind isEqual:@"page"]) { endPage(); beginPage(); }
        else if ([kind isEqual:@"space"]) y -= [b[@"height"] doubleValue];
        else if ([kind isEqual:@"title"]) drawText(value,LM,PW-LM-RM,19,24,@"TimesNewRomanPS-BoldMT",13);
        else if ([kind isEqual:@"h1"]) drawText(value,LM,PW-LM-RM,15,19,@"TimesNewRomanPS-BoldMT",10);
        else if ([kind isEqual:@"h2"]) drawText(value,LM,PW-LM-RM,11.5,15,@"TimesNewRomanPS-BoldMT",7);
        else if ([kind isEqual:@"para"]) drawText(value,LM,PW-LM-RM,10.5,15,@"TimesNewRomanPSMT",8);
        else if ([kind isEqual:@"code"]) {
            for (NSString *line in [value componentsSeparatedByString:@"\n"])
                drawText(line.length ? line : @" ",LM+7,PW-LM-RM-14,7.3,9,@"Menlo-Regular",0);
            y -= 10;
        }
        else if ([kind isEqual:@"table"]) drawTable(b[@"rows"]);
        else if ([kind isEqual:@"diagram"]) drawDiagram();
    }
    endPage(); CGPDFContextClose(ctx); CGContextRelease(ctx);
    return 0;
}}
