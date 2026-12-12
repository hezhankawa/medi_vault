# MediVault — Smart Medical Inventory & Expiration Tracker

## Overview
MediVault is a Flutter mobile application built using **Clean MVVM Architecture** and **Material 3**. It enables pharmacies, clinics, and medical laboratories to track stock quantities, monitor batch numbers, receive expiration alerts, and visualize inventory health using a custom-rendered vector Donut Chart.

## Features
- **Interactive Analytics Dashboard**: Real-time custom-painted Donut Chart (`CustomPainter`) breaking down supplies into *Optimal*, *Low Stock*, *Expiring Soon*, and *Expired*.
- **Priority Alerts**: Automatic detection of items below minimum threshold or expiring within 30 days.
- **Persistent Local Storage**: Asynchronous JSON serialization via `path_provider` and `dart:io`.
- **Full CRUD & Search**: Add, edit, adjust quantities, delete with Undo support, search by name/batch, and filter by status.

## Quick Setup
1. Run `flutter create medi_vault` in your terminal (or copy the `lib/` folder and `pubspec.yaml` into your existing `medi_vault` project).
2. Run `flutter pub get`.
3. Run `flutter run`.
