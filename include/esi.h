/* ESI - EtherCAT Slave Information
 *
 * 2013-10-04 Frank Jeschke <fjeschke@synapticon.com>
 */

#ifndef ESI_H
#define ESI_H

#include "sii.h"
#include <unistd.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct _esi_data EsiData;

EsiData *esi_init(const char *file);
EsiData *esi_init_file(const char *file);
EsiData *esi_init_string(const unsigned char *file, size_t size);

void esi_release(EsiData *esi);

void esi_print_xml(EsiData *esi);
void esi_print_sii(EsiData *esi);

int esi_parse(EsiData *esi, int device_number, int include_pdo_strings);

SiiInfo *esi_get_sii(EsiData *esi);

/* ------------------------------------------------------------------ */
/* CoE object dictionary                                              */
/* ------------------------------------------------------------------ */

/*
 * A single dictionary entry. Complex objects (RECORD / ARRAY) are expanded
 * into one entry per sub-index, so the list is flat and sorted by
 * (index, subindex).
 */
struct _esi_dict_entry {
	uint16_t index;
	uint8_t  subindex;
	char    *name;         /* owned, may be NULL */
	char    *type;         /* owned, ESI type name, e.g. "UDINT", "STRING(10)" */
	uint32_t bit_size;
	char    *access;       /* owned, "ro" / "rw" / "wo" / ... */
	char    *default_data; /* owned, raw hex text from <DefaultData>, may be NULL */
};

struct _esi_dict {
	struct _esi_dict_entry *entries;
	size_t count;
	size_t cap;
};

typedef struct _esi_dict EsiDict;

/*
 * Parse the CoE object dictionary (<Dictionary>) of the given device.
 * Returns NULL when the device has no dictionary or on allocation failure.
 * Release the result with esi_dict_release().
 */
EsiDict *esi_parse_dictionary(EsiData *esi, int device_number);

void esi_dict_release(EsiDict *dict);

/* Number of entries in the dictionary. */
size_t esi_dict_count(const EsiDict *dict);

/* Entry accessor, NULL when out of range. */
const struct _esi_dict_entry *esi_dict_entry(const EsiDict *dict, size_t i);

#ifdef __cplusplus
}
#endif

#endif /* ESI_H */
