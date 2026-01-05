#include <stdio.h>
#include <time.h>
#include <Windows.h>
#include "skiplist.h"

#define TEST(label, points) { \
	puts(">>> Test: " label); \
	bool ok = true; \
	int max = points; \
	__try {

#define END_TEST \
	} __except(ok = false, EXCEPTION_EXECUTE_HANDLER) { \
		printf(">>> Exception: file: %s, line: %i\n", __FILE__, __LINE__); } \
	int pts = ok ? max : 0; \
	points += pts; \
	maxpts += max; \
	printf(">>> Result: %s (%i)\n", ok ? "PASS" : "FAIL", pts); }

#define CHECK(exp1, exp2) \
	ok = (exp1) == (exp2);

#define MEASURE(label, variable) \
	printf(label); \
	clock_t variable; { \
	clock_t t2, t1 = clock();

#define END_MEASURE(variable) \
	t2 = clock(); \
	variable = t2 - t1; \
	printf(": %ims\n", variable * 1000 / CLOCKS_PER_SEC); }

#define BIG_SIZE	1 << MAX_HEIGHT
#define SMALL_SIZE	1 << (MAX_HEIGHT - 2)
#define TEST_NUM	1 << (MAX_HEIGHT - 5)
#define TIME_CONST	2.3

int random() { return rand() * rand(); }

int main() {
	int points = 0, maxpts = 0;

	TEST("Create an empty list. Size should be 0.", 5)
		skiplist sl;
		skiplist_(&sl);
		CHECK(0, size(&sl));
		skiplist__(&sl);
	END_TEST

	TEST("Add a few elements. Size should grow.", 10)
		skiplist sl;
		skiplist_(&sl);
		CHECK(0, size(&sl));
		insert(&sl, 3);
		CHECK(1, size(&sl));
		insert(&sl, 42);
		CHECK(2, size(&sl));
		insert(&sl, 0);
		CHECK(3, size(&sl));
		insert(&sl, -100);
		CHECK(4, size(&sl));
		insert(&sl, 6);
		CHECK(5, size(&sl));
		skiplist__(&sl);
	END_TEST

	TEST("Add a few elements. Elements should be in the list.", 10)
		skiplist sl;
		skiplist_(&sl);
		insert(&sl, 3);
		insert(&sl, -23123);
		insert(&sl, 2222);
		CHECK(true, contains(&sl, 3));
		CHECK(true, contains(&sl, -23123));
		CHECK(true, contains(&sl, 2222));
		CHECK(false, contains(&sl, 0));
		CHECK(false, contains(&sl, 1));
		CHECK(false, contains(&sl, 5765));
		skiplist__(&sl);
	END_TEST

	TEST("Try to add duplicate elements. Size should not grow.", 10)
		skiplist sl;
		skiplist_(&sl);
		insert(&sl, 9);
		insert(&sl, 7);
		insert(&sl, 21);
		insert(&sl, 9);
		insert(&sl, 9);
		insert(&sl, 24);
		insert(&sl, 7);
		CHECK(4, size(&sl));
		CHECK(true, contains(&sl, 9));
		CHECK(true, contains(&sl, 7));
		CHECK(true, contains(&sl, 21));
		CHECK(true, contains(&sl, 24));
		skiplist__(&sl);
	END_TEST

	TEST("Delete a few elements. Size should shrink.", 10)
		skiplist sl;
		skiplist_(&sl);
		insert(&sl, 12);
		insert(&sl, 89);
		insert(&sl, 100);
		insert(&sl, 56);
		insert(&sl, 86);
		insert(&sl, 5);
		CHECK(6, size(&sl));
		erase(&sl, 12);
		CHECK(5, size(&sl));
		erase(&sl, 5);
		CHECK(4, size(&sl));
		erase(&sl, 100);
		CHECK(3, size(&sl));
		erase(&sl, 89);
		CHECK(2, size(&sl));
		skiplist__(&sl);
	END_TEST

	TEST("Delete a few elements. They should disappear.", 10)
		skiplist sl;
		skiplist_(&sl);
		insert(&sl, 12);
		insert(&sl, 89);
		insert(&sl, 100);
		insert(&sl, 56);
		insert(&sl, 86);
		insert(&sl, 5);
		erase(&sl, 12);
		erase(&sl, 5);
		erase(&sl, 100);
		erase(&sl, 89);
		CHECK(false, contains(&sl, 12));
		CHECK(false, contains(&sl, 5));
		CHECK(false, contains(&sl, 100));
		CHECK(false, contains(&sl, 89));
		CHECK(true, contains(&sl, 86));
		CHECK(true, contains(&sl, 56));
		skiplist__(&sl);
	END_TEST

	TEST("Delete non-existent elements. Size should stay the same.", 10)
		skiplist sl;
		skiplist_(&sl);
		insert(&sl, 3);
		insert(&sl, 4);
		insert(&sl, 5);
		insert(&sl, 9);
		CHECK(4, size(&sl));
		erase(&sl, 0);
		erase(&sl, 7);
		CHECK(4, size(&sl));
		CHECK(true, contains(&sl, 3));
		CHECK(true, contains(&sl, 4));
		CHECK(true, contains(&sl, 5));
		CHECK(true, contains(&sl, 9));
		skiplist__(&sl);
	END_TEST

	TEST("Build a small and a large set. Operation times on the two should be within a factor of ~2", 15)
		skiplist small_sl, big_sl;
		skiplist_(&small_sl);
		skiplist_(&big_sl);
		while (size(&small_sl) < SMALL_SIZE) {
			insert(&small_sl, random());
		}
		while (size(&big_sl) < BIG_SIZE) {
			insert(&big_sl, random());
		}

		MEASURE("Insert into small set", small_insert)
			for (size_t i = 0; i < TEST_NUM; ++i) {
				insert(&small_sl, random());
			}
		END_MEASURE(small_insert)

		MEASURE("Erase from small set", small_erase)
			for (size_t i = 0; i < TEST_NUM; ++i) {
				erase(&small_sl, random());
			}
		END_MEASURE(small_erase)

		MEASURE("Query small set", small_contains)
			for (size_t i = 0; i < TEST_NUM; ++i) {
				contains(&small_sl, random());
			}
		END_MEASURE(small_contains)

		MEASURE("Insert into big set", big_insert)
			for (size_t i = 0; i < TEST_NUM; ++i) {
				insert(&big_sl, random());
			}
		END_MEASURE(big_insert)

		MEASURE("Erase from big set", big_erase)
			for (size_t i = 0; i < TEST_NUM; ++i) {
				erase(&big_sl, random());
			}
		END_MEASURE(big_erase)

		MEASURE("Query big set", big_contains)
			for (size_t i = 0; i < TEST_NUM; ++i) {
				contains(&big_sl, random());
			}
		END_MEASURE(big_contains)

		CHECK(true, small_insert * TIME_CONST >= big_insert);
		CHECK(true, small_erase * TIME_CONST >= big_erase);
		CHECK(true, small_contains * TIME_CONST >= big_contains);

		skiplist__(&small_sl);
		skiplist__(&big_sl);
	END_TEST

		printf(">>> TOTAL POINTS: %i/%i\n\n", points, maxpts);
}
