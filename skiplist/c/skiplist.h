#pragma once
#include <stdbool.h>
#define MAX_HEIGHT 21
typedef int value_t;

typedef struct _node* pnode;
typedef struct _node {
	value_t value;
	size_t height;
	pnode* nexts;
} node, * pnode;

typedef struct _skiplist {
	size_t num;
	pnode min, max;
	pnode prevs[MAX_HEIGHT];
} skiplist, * pskiplist;

void node_(pnode _node, value_t _value, size_t _height);
void node__(pnode _node);
void skiplist_(pskiplist _skiplist);
void skiplist__(pskiplist _skiplist);
size_t size(pskiplist _skiplist);
bool contains(pskiplist _skiplist, value_t _value);
void insert(pskiplist _skiplist, value_t _value);
void erase(pskiplist _skiplist, value_t _value);
void print(pskiplist _skiplist);
