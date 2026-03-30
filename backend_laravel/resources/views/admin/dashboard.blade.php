@extends('admin.layout')

@section('title', 'Dashboard')
@section('page_title', 'Operational Overview')

@section('content')
    <div class="row g-4 mb-4">
        <!-- KPI Row -->
        <div class="col-md-4">
            <div class="card p-4 border-start border-primary border-4">
                <div class="d-flex justify-content-between align-items-start">
                    <div>
                        <h6 class="text-muted text-uppercase small fw-bold">Total Units Collected</h6>
                        <h2 class="mb-0 fw-bold">{{ number_format($totalUnits) }}</h2>
                    </div>
                    <div class="bg-primary bg-opacity-10 p-2 rounded">
                        <i data-lucide="package" class="text-primary"></i>
                    </div>
                </div>
                <p class="mb-0 mt-3 text-success small fw-medium">
                    <i data-lucide="trending-up" class="d-inline-block align-middle" size="14"></i> Items rescued from waste
                </p>
            </div>
        </div>
        <div class="col-md-4">
            <div class="card p-4 border-start border-info border-4">
                <div class="d-flex justify-content-between align-items-start">
                    <div>
                        <h6 class="text-muted text-uppercase small fw-bold">Logistics Cost</h6>
                        <h2 class="mb-0 fw-bold">£{{ number_format($totalTripCosts, 2) }}</h2>
                    </div>
                    <div class="bg-info bg-opacity-10 p-2 rounded">
                        <i data-lucide="truck" class="text-info"></i>
                    </div>
                </div>
                <p class="mb-0 mt-3 text-muted small">Cost of collection trips</p>
            </div>
        </div>
        <div class="col-md-4">
            <div class="card p-4 border-start border-warning border-4">
                <div class="d-flex justify-content-between align-items-start">
                    <div>
                        <h6 class="text-muted text-uppercase small fw-bold">Efficiency KPI</h6>
                        <h2 class="mb-0 fw-bold">£{{ number_format($efficiencyKpi, 2) }}</h2>
                    </div>
                    <div class="bg-warning bg-opacity-10 p-2 rounded">
                        <i data-lucide="activity" class="text-warning"></i>
                    </div>
                </div>
                <p class="mb-0 mt-3 text-muted small">Logistics cost per unit</p>
            </div>
        </div>
    </div>

    <div class="row g-4">
        <div class="col-lg-8">
            <div class="card p-4 h-100">
                <h5 class="fw-bold mb-4">Recent Activity</h5>
                <div class="table-responsive">
                    <table class="table table-hover">
                        <thead class="table-light">
                            <tr>
                                <th>ID</th>
                                <th>Status</th>
                                <th>Items</th>
                                <th>Location</th>
                            </tr>
                        </thead>
                        <tbody>
                            <tr>
                                <td>#1024</td>
                                <td><span class="badge bg-success-subtle text-success">Completed</span></td>
                                <td>12 units</td>
                                <td>Cairo</td>
                            </tr>
                            <tr>
                                <td>#1025</td>
                                <td><span class="badge bg-warning-subtle text-warning">Pending</span></td>
                                <td>8 units</td>
                                <td>Alexandria</td>
                            </tr>
                            <tr class="text-muted">
                                <td colspan="4" class="text-center py-4 italic">Recent data placeholders... Full history in
                                    Reports</td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
        <div class="col-lg-4">
            <div class="card p-4 bg-primary text-white h-100">
                <h5 class="fw-bold mb-3">Quick Insights</h5>
                <p class="small opacity-75">Visual analytics have been moved to the dedicated reports section for
                    specialized analysis.</p>
                <a href="{{ route('admin.reports') }}" class="btn btn-light w-100 mt-auto fw-bold py-2">
                    <i data-lucide="external-link" class="me-2" size="16"></i> Go to Reports
                </a>
            </div>
        </div>
    </div>
@endsection