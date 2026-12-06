#import <MulleObjCOSBaseFoundation/MulleObjCOSBaseFoundation.h>


//
// Regression test for: -setPathUTF8String: leaked its autoreleased NSString
// temporary (BUGREPORT-nsbundle-setpathutf8string-leak).
//
// The old implementation built _path with
//    [NSString stringWithUTF8String:s]
// (+stringWithUTF8String: returns an autoreleased object) and copied it into
// _path. The autoreleased temporary was only reclaimed when an enclosing pool
// drained. -setPathUTF8String: is reachable very early (NSBundle mainBundle
// setup), where there may be no draining pool, so the temporary leaked.
//
// The fix derives -bundlePath from the inherited pathUTF8String on demand, so
// no autoreleased NSString temporary is created at all.
//
// This test sets the path *outside* any autorelease pool on purpose. With the
// test allocator enabled, a leak is reported when the process exits. There is
// no explicit leak assertion: a clean exit is the success condition.
//
int   main( int argc, char *argv[])
{
   NSBundle   *bundle;
   char       *path;

   //
   // A path that is not equal to what is already stored, so that a naive
   // implementation actually does the copy work (and would leak the temp).
   //
   path = "/tmp/mulle-nsbundle-set-path-no-leak.bundle";

   bundle = [NSBundle mulleBundleWithPathUTF8String:path];
   if( ! bundle)
   {
      mulle_printf( "mulleBundleWithPathUTF8String: FAIL\n");
      return( 1);
   }

   //
   // Re-set the path outside of any autorelease pool. The old code created an
   // autoreleased NSString temporary here, which would never be released.
   //
   [bundle setPathUTF8String:path];

   // ... and set it again to exercise the replace (release old) branch
   [bundle setPathUTF8String:"/tmp/mulle-nsbundle-set-path-no-leak.other"];

   // the string free and NSString accessors must agree with the last set
   if( strcmp( [bundle pathUTF8String],
               "/tmp/mulle-nsbundle-set-path-no-leak.other") != 0)
   {
      mulle_printf( "pathUTF8String: FAIL\n");
      return( 1);
   }
   mulle_printf( "pathUTF8String: OK\n");

   if( ! [[bundle bundlePath] isEqualToString:
               @"/tmp/mulle-nsbundle-set-path-no-leak.other"])
   {
      mulle_printf( "bundlePath: FAIL\n");
      return( 1);
   }
   mulle_printf( "bundlePath: OK\n");

   // clearing the path must release the stored char * (no dangling)
   [bundle setPathUTF8String:NULL];
   if( [bundle pathUTF8String])
   {
      mulle_printf( "clear path: FAIL\n");
      return( 1);
   }
   if( [bundle bundlePath])
   {
      mulle_printf( "clear bundlePath: FAIL\n");
      return( 1);
   }
   mulle_printf( "clear path: OK\n");

   return( 0);
}
