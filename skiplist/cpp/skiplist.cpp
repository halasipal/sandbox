#pragma once
#include <random>
#include "skiplist.h"

static std::random_device random;

template<typename T>
inline SkipList<T>::node::node(T value, size_t height) : value(value), height(height) {
	nexts = new node * [height];
}

template<typename T>
inline SkipList<T>::node::~node() {
	delete[] nexts;
}

template<typename T>
inline SkipList<T>::SkipList() : num(0) {
	min = new node(MIN_VALUE);
	max = new node(MAX_VALUE);
	for (int i = 0; i < min->height; ++i) { min->nexts[i] = max; }
}

template<typename T>
inline SkipList<T>::~SkipList() {
	while (num) { erase(min->nexts[0]->value); }
	delete min, max;
}

template<typename T>
inline size_t SkipList<T>::size() const {
	return num;
}

template<typename T>
inline bool SkipList<T>::contains(T value) {
	node* act = min;
	for (int i = MAX_HEIGHT; i--; prevs[i] = act) {
		for (; act->nexts[i]->value < value; act = act->nexts[i]);
	}
	return act->nexts[0]->value == value;
}

template<typename T>
inline void SkipList<T>::insert(T value) {
	if (!contains(value)) {
		node* prev = prevs[0];
		node* next = prev->nexts[0];
		int size = 1;
		for (; size < MAX_HEIGHT && random() % 2; ++size);
		node* act = new node(value, size);
		for (int i = 0; i < size; ++i) {
			act->nexts[i] = prevs[i]->nexts[i];
			prevs[i]->nexts[i] = act;
		}
		++num;
	}
}

template<typename T>
inline void SkipList<T>::erase(T value) {
	if (contains(value)) {
		node* prev = prevs[0];
		node* act = prev->nexts[0];
		for (int i = 0; i < act->height; ++i) {
			prevs[i]->nexts[i] = act->nexts[i];
		}
		--num;
		delete act;
	}
}
