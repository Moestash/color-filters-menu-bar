// Undocumented MediaAccessibility exports used by macOS Display settings.
#include <stdint.h>
extern const double kMADisplayFilterPrefSingleColorIntensityMin;
extern const double kMADisplayFilterPrefSingleColorIntensityMax;
int32_t MADisplayFilterPrefGetCategoryEnabled(uint64_t category);
void MADisplayFilterPrefSetCategoryEnabled(uint64_t category, int32_t enabled);
uint64_t MADisplayFilterPrefGetType(uint64_t category);
void MADisplayFilterPrefSetType(uint64_t category, uint64_t type);
double MADisplayFilterPrefGetSingleColorIntensity(void);
void MADisplayFilterPrefSetSingleColorIntensity(double value);
double MADisplayFilterPrefGetSingleColorHue(void);
void MADisplayFilterPrefSetSingleColorHue(double value);