#import "SpectacleLoginItemHelper.h"

#import <ServiceManagement/ServiceManagement.h>

@implementation SpectacleLoginItemHelper

+ (BOOL)isEnabled
{
  return SMAppService.mainAppService.status == SMAppServiceStatusEnabled;
}

+ (BOOL)setEnabled:(BOOL)enabled error:(NSError **)error
{
  SMAppService *service = SMAppService.mainAppService;
  return enabled ? [service registerAndReturnError:error] : [service unregisterAndReturnError:error];
}

@end
