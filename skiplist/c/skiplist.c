#include <time.h>
#include <stdio.h>
#include <Windows.h>
#include "skiplist.h"
#define MIN_VALUE INT_MIN
#define MAX_VALUE INT_MAX

void node_(pnode _node, value_t _value, size_t _height) {
	_node->value = _value;
	_node->height = _height;
	_node->nexts = (pnode*)malloc(_height * sizeof(pnode));
}
void node__(pnode _node) {
	free(_node->nexts);
}
void skiplist_(pskiplist _skiplist) {
	_skiplist->num = 0;
	pnode min = _skiplist->min = (pnode)malloc(sizeof(node));
	pnode max = _skiplist->max = (pnode)malloc(sizeof(node));
	node_(min, MIN_VALUE, MAX_HEIGHT);
	node_(max, MAX_VALUE, MAX_HEIGHT);
	if (min) for (int i = 0; i < MAX_HEIGHT; ++i) { min->nexts[i] = max; }
	srand((unsigned int)time(NULL));
}
void skiplist__(pskiplist _skiplist) {
	pnode min = _skiplist->min;
	while (_skiplist->num) {
		erase(_skiplist, min->nexts[0]->value);
	}
	node__(min); free(min);
	node__(_skiplist->max);
	free(_skiplist->max);
}
size_t size(pskiplist _skiplist) {
	return _skiplist->num;
}
bool contains(pskiplist _skiplist, value_t _value) {
	pnode act = _skiplist->min;
	for (int i = MAX_HEIGHT; i--; _skiplist->prevs[i] = act) {
		for (; act->nexts[i]->value < _value; act = act->nexts[i]);
	}
	return act->nexts[0]->value == _value;
}
void insert(pskiplist _skiplist, value_t _value) {
	if (!contains(_skiplist, _value)) {
		pnode prev = _skiplist->prevs[0];
		pnode next = prev->nexts[0];
		pnode act = (pnode)malloc(sizeof(node));
		if (act) {
			size_t size = 1;
			for (; size < MAX_HEIGHT && rand() % 2; ++size);
			node_(act, _value, size);
			for (int i = 0; i < size; ++i) {
				act->nexts[i] = _skiplist->prevs[i]->nexts[i];
				_skiplist->prevs[i]->nexts[i] = act;
			}
			_skiplist->num++;
		}
	}
}
void erase(pskiplist _skiplist, value_t _value) {
	if (contains(_skiplist, _value)) {
		pnode act = _skiplist->prevs[0]->nexts[0];
		for (int i = 0; i < act->height; ++i) {
			_skiplist->prevs[i]->nexts[i] = act->nexts[i];
		}
		_skiplist->num--;
		node__(act);
	}
}
void print(pskiplist _skiplist) {
	printf("%lli: [ ", _skiplist->num);
	for (pnode act = _skiplist->min; (act = act->nexts[0]) != _skiplist->max;) {
		printf("%i ", act->value);
	}
	puts("]");
}
