//
//  MulleBundle+Data.h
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
#import "import.h"

#import <MulleObjCBundleFoundation/MulleBundle.h>


//
// Convenience wrappers that dress the string free resource lookup of
// MulleBundle in Foundation object types. Because NSBundle is a MulleBundle,
// it gets these for free as well.
//
// The data is served from the mapped zip/embedded archive when the bundle is
// zip backed (zero copy, wrapped as immutable NSData) and otherwise read from
// the filesystem. All return nil if the resource is not found.
//
@interface MulleBundle( Data)

// char * in, NSData * out (name/extension/subdirectory are UTF-8)

- (NSData *) dataForResourceUTF8String:(char *) name
                                ofType:(char *) extension;

- (NSData *) dataForResourceUTF8String:(char *) name
                                ofType:(char *) extension
                           inDirectory:(char *) subdirectory;

// NSString convenience (same semantics, arguments converted to UTF-8)

- (NSData *) dataForResource:(NSString *) name
                      ofType:(NSString *) extension;

- (NSData *) dataForResource:(NSString *) name
                      ofType:(NSString *) extension
                 inDirectory:(NSString *) subdirectory;

@end
