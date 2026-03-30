@extends('admin.layout')

@section('title', 'Analytics Reports')
@section('page_title', 'Analytics & Reports')

@section('styles')
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        .chart-container {
            position: relative;
            height: 300px;
        }
    </style>
@endsection

@section('content')
    <div class="row mb-4">
        <div class="col-12">
            <div class="card p-4 d-flex flex-row justify-content-between align-items-center">
                <div>
                    <h5 class="fw-bold mb-0">System-wide Visualizations</h5>
                    <p class="text-muted small mb-0">Deep dive into collection patterns and categorical data</p>
                </div>
                <div class="d-flex gap-2">
                    <button class="btn btn-outline-secondary btn-sm"><i data-lucide="download" class="me-1"></i> Export
                        PDF</button>
                    <button class="btn btn-primary btn-sm"><i data-lucide="printer" class="me-1"></i> Print Report</button>
                </div>
            </div>
        </div>
    </div>

    <div class="row g-4">
        <!-- Governorate Chart -->
        <div class="col-lg-8">
            <div class="card p-4">
                <h6 class="fw-bold mb-4">Waste Distribution by Governorate</h6>
                <div class="chart-container">
                    <canvas id="govChart"></canvas>
                </div>
            </div>
        </div>

        <!-- Category Chart -->
        <div class="col-lg-4">
            <div class="card p-4">
                <h6 class="fw-bold mb-4">Medicine Categories</h6>
                <div class="chart-container">
                    <canvas id="categoryChart"></canvas>
                </div>
            </div>
        </div>

        <!-- City Chart -->
        <div class="col-12">
            <div class="card p-4">
                <h6 class="fw-bold mb-4">Top 10 Cities by Collection Volume</h6>
                <div class="chart-container" style="height: 400px;">
                    <canvas id="cityChart"></canvas>
                </div>
            </div>
        </div>
    </div>
@endsection

@section('scripts')
    <script>
        // Governorate Chart
        const govCtx = document.getElementById('govChart').getContext('2d');
        new Chart(govCtx, {
            type: 'bar',
            data: {
                labels: {!! json_encode($govStats->pluck('governorate')) !!},
                datasets: [{
                    label: 'Units Collected',
                    data: {!! json_encode($govStats->pluck('total_units')) !!},
                    backgroundColor: 'rgba(37, 99, 235, 0.7)',
                    borderColor: 'rgba(37, 99, 235, 1)',
                    borderWidth: 1,
                    borderRadius: 5
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                scales: {
                    y: {
                        beginAtZero: true,
                        grid: { borderDash: [5, 5] }
                    },
                    x: { grid: { display: false } }
                }
            }
        });

        // Category Chart
        const catCtx = document.getElementById('categoryChart').getContext('2d');
        new Chart(catCtx, {
            type: 'doughnut',
            data: {
                labels: {!! json_encode($categoryStats->pluck('category')) !!},
                datasets: [{
                    data: {!! json_encode($categoryStats->pluck('total_units')) !!},
                    backgroundColor: [
                        '#2563eb', '#0ea5e9', '#f59e0b', '#ef4444', '#8b5cf6', '#ec4899'
                    ],
                    borderWidth: 0
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: { position: 'bottom' },
                    cutout: '70'
                }
            }
        });

        // City Chart
        const cityCtx = document.getElementById('cityChart').getContext('2d');
        new Chart(cityCtx, {
            type: 'bar',
            data: {
                labels: {!! json_encode($cityStats->pluck('city')) !!},
                datasets: [{
                    label: 'Units',
                    data: {!! json_encode($cityStats->pluck('total_units')) !!},
                    backgroundColor: 'rgba(14, 165, 233, 0.7)',
                    borderColor: 'rgba(14, 165, 233, 1)',
                    borderWidth: 1,
                    borderRadius: 5
                }]
            },
            options: {
                indexAxis: 'y',
                responsive: true,
                maintainAspectRatio: false,
                scales: {
                    x: {
                        beginAtZero: true,
                        grid: { borderDash: [5, 5] }
                    },
                    y: { grid: { display: false } }
                }
            }
        });
    </script>
@endsection