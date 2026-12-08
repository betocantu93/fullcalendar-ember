// Port of the "year-continuous" demo on https://fullcalendar.io/demos (FullCalendar 7.1.5 site): theme picker,
// per-theme toolbar and options in ../lib/fcio.
import FcioDemo from '../lib/fcio/demo.gts';
import { DEMOS } from '../lib/fcio/specs.ts';

const demo = DEMOS['year-continuous']!;

<template><FcioDemo @demo={{demo}} /></template>
