//
//  MulleBundle+Data.m
//  MulleObjCOSBaseFoundation
//
//  Copyright (c) 2026 Nat! - Mulle kybernetiK.
//  All rights reserved.
//
//
//  Redistribution and use in source and binary forms, with or without
//  modification, are permitted provided that the following conditions are met:
//
//  Redistributions of source code must retain the above copyright notice, this
//  list of conditions and the following disclaimer.
//
//  Redistributions in binary form must reproduce the above copyright notice,
//  this list of conditions and the following disclaimer in the documentation
//  and/or other materials provided with the distribution.
//
//  Neither the name of Mulle kybernetiK nor the names of its contributors
//  may be used to endorse or promote products derived from this software
//  without specific prior written permission.
//
//  THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
//  AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
//  IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
//  ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE
//  LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
//  CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
//  SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
//  INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
//  CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
//  ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
//  POSSIBILITY OF SUCH DAMAGE.
//
#import "MulleBundle+Data.h"

// other files in this library
#import "NSData+OSBase.h"


@implementation MulleBundle( Data)

//
// Try the (zero copy) mapping first: zip and embedded bundles serve the bytes
// directly out of the mapped archive. Filesystem bundles fall back to reading
// the resolved file.
//
- (NSData *) dataForResourceUTF8String:(char *) name
                                ofType:(char *) extension
                           inDirectory:(char *) subdirectory
{
   void    *bytes;
   char    *path;
   size_t  length;

   length = 0;
   bytes  = [self dataForResourceUTF8String:name
                                     ofType:extension
                                inDirectory:subdirectory
                                     length:&length];
   if( bytes)
      return( [NSData dataWithBytesNoCopy:bytes
                                   length:(NSUInteger) length
                             freeWhenDone:NO]);

   path = [self pathForResourceUTF8String:name
                                   ofType:extension
                              inDirectory:subdirectory];
   if( ! path)
      return( nil);

   return( [NSData dataWithContentsOfFile:[NSString stringWithUTF8String:path]]);
}


- (NSData *) dataForResourceUTF8String:(char *) name
                                ofType:(char *) extension
{
   return( [self dataForResourceUTF8String:name
                                    ofType:extension
                               inDirectory:NULL]);
}


- (NSData *) dataForResource:(NSString *) name
                      ofType:(NSString *) extension
                 inDirectory:(NSString *) subdirectory
{
   return( [self dataForResourceUTF8String:(char *) [name UTF8String]
                                    ofType:(char *) [extension UTF8String]
                               inDirectory:(char *) [subdirectory UTF8String]]);
}


- (NSData *) dataForResource:(NSString *) name
                      ofType:(NSString *) extension
{
   return( [self dataForResource:name
                          ofType:extension
                     inDirectory:nil]);
}

@end
