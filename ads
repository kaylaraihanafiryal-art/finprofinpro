<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Sector Seven | Sistem Rekonsiliasi & Inventory Terpusat</title>
  
  <!-- FontAwesome for Premium Icons -->
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
  
  <!-- Stylesheets -->
  <link rel="stylesheet" href="styles.css">
  
  <!-- SQL.js WebAssembly Library (Loads literal SQLite engine in browser) -->
  <script src="https://cdnjs.cloudflare.com/ajax/libs/sql.js/1.8.0/sql-wasm.js"></script>
</head>
<body>

  <div id="app-shell">
    
    <!-- Sidebar Navigation -->
    <aside>
      <div class="sidebar-header">
        <h1>Sector Seven</h1>
        <span>Operations Hub</span>
      </div>
      
      <ul class="sidebar-menu">
        <li data-screen="dashboard" class="active">
          <a><i class="fas fa-chart-pie"></i> Dashboard</a>
        </li>
        <li data-screen="transactions">
          <a><i class="fas fa-receipt"></i> Transaksi Penjualan</a>
        </li>
        <li data-screen="reconciliation">
          <a><i class="fas fa-balance-scale"></i> Rekonsiliasi Pembayaran</a>
        </li>
        <li data-screen="inventory">
          <a><i class="fas fa-boxes"></i> Inventory Stok <span id="low-stock-badge" class="menu-badge" style="display: none;">0</span></a>
        </li>
        <li data-screen="recipes">
          <a><i class="fas fa-mortar-pestle"></i> Resep Produk</a>
        </li>
        <li data-screen="waste">
          <a><i class="fas fa-trash-alt"></i> Waste Bahan Baku</a>
        </li>
        <li data-screen="reports">
          <a><i class="fas fa-file-invoice-dollar"></i> Laporan Keuangan</a>
        </li>
      </ul>
      
      <div class="sidebar-footer">
        <div class="db-status">
          <div id="db-indicator" class="db-indicator"></div>
          <span>SQLite Engine Connected</span>
        </div>
        <button class="btn-reset" onclick="triggerResetDatabase()">
          <i class="fas fa-sync-alt"></i> Reset Database
        </button>
      </div>
    </aside>

    <!-- Main Content Area -->
    <main>
      
      <!-- Alert Notifications Banner Container -->
      <div id="global-alert-container" style="display: none;"></div>

      <!-- App Header Bar -->
      <div class="app-header">
        <div class="header-title">
          <h2 id="header-display-title">Sistem Operasional Terintegrasi</h2>
          <p id="header-display-subtitle">Real-time monitoring, financial reconciliation, and inventory manager.</p>
        </div>
        <div class="header-actions">
          <button class="btn-secondary" onclick="openModal('modal-add-waste')">
            <i class="fas fa-dumpster"></i> Catat Waste
          </button>
          <button class="btn-primary" onclick="openModal('modal-add-tx')">
            <i class="fas fa-plus-circle"></i> Transaksi Baru
          </button>
        </div>
      </div>

      <!-- ============================================== -->
      <!-- 1. SCREEN: DASHBOARD -->
      <!-- ============================================== -->
      <section id="screen-dashboard" class="app-screen active">
        <!-- KPIs Row -->
        <div class="grid-4">
          <div class="card kpi-card">
            <div class="kpi-data">
              <span class="kpi-title">Omset Penjualan</span>
              <h3 id="db-rev" class="kpi-value">Rp 0</h3>
              <span class="kpi-change positive"><i class="fas fa-arrow-up"></i> Live updates</span>
            </div>
            <div class="kpi-icon" style="color: var(--accent-blue);"><i class="fas fa-wallet"></i></div>
          </div>
          
          <div class="card kpi-card">
            <div class="kpi-data">
              <span class="kpi-title">Tingkat Rekonsiliasi</span>
              <h3 id="db-recon-percent" class="kpi-value">0%</h3>
              <span class="kpi-change positive"><i class="fas fa-check-circle"></i> Otomatis</span>
            </div>
            <div class="kpi-icon" style="color: var(--accent-cyan);"><i class="fas fa-calculator"></i></div>
          </div>

          <div class="card kpi-card">
            <div class="kpi-data">
              <span class="kpi-title">Peringatan Stok</span>
              <h3 id="db-alerts-count" class="kpi-value">0</h3>
              <span class="kpi-change negative"><i class="fas fa-bell"></i> Bahan menipis</span>
            </div>
            <div class="kpi-icon" style="color: var(--accent-rose);"><i class="fas fa-exclamation-triangle"></i></div>
          </div>

          <div class="card kpi-card">
            <div class="kpi-data">
              <span class="kpi-title">Biaya Waste</span>
              <h3 id="db-waste-cost" class="kpi-value">Rp 0</h3>
              <span class="kpi-change negative"><i class="fas fa-trash-alt"></i> Akumulasi kerugian</span>
            </div>
            <div class="kpi-icon" style="color: var(--accent-amber);"><i class="fas fa-dumpster"></i></div>
          </div>
        </div>

        <!-- Charts Grid -->
        <div class="grid-2">
          <div class="card chart-container">
            <div class="chart-header">
              <h3>Tren Penjualan Mingguan (POS)</h3>
              <span style="font-size: 0.8rem; color: var(--text-muted);">Nilai Nominal dalam Rupiah</span>
            </div>
            <div id="sales-trend-chart" class="chart-canvas"></div>
          </div>
          
          <div class="card chart-container">
            <div class="chart-header">
              <h3>Pembagian Metode Pembayaran (Sukses)</h3>
              <span style="font-size: 0.8rem; color: var(--text-muted);">Kontribusi Pembayaran</span>
            </div>
            <div id="payment-method-chart"></div>
          </div>
        </div>

        <!-- Alerts and Activity Row -->
        <div class="grid-2">
          <div class="card">
            <div class="chart-header" style="margin-bottom: 1rem;">
              <h3>Log Peringatan Bahan Baku (Low Stock)</h3>
            </div>
            <div id="dashboard-alerts" style="display: flex; flex-direction: column; gap: 0.75rem;"></div>
          </div>

          <div class="card">
            <div class="chart-header" style="margin-bottom: 0rem;">
              <h3>Transaksi Terbaru</h3>
              <button class="btn-secondary" style="padding: 0.25rem 0.5rem; font-size: 0.75rem;" onclick="switchScreen('transactions')">Lihat Semua</button>
            </div>
            <div id="dashboard-recent-tx"></div>
          </div>
        </div>
      </section>

      <!-- ============================================== -->
      <!-- 2. SCREEN: TRANSACTIONS -->
      <!-- ============================================== -->
      <section id="screen-transactions" class="app-screen">
        <div class="card" style="display: flex; flex-direction: column; gap: 1rem;">
          <div style="display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid var(--glass-border); padding-bottom: 1rem;">
            <h3 style="font-size: 1.2rem; font-weight: 700;">Daftar Seluruh Transaksi Penjualan</h3>
            
            <!-- Filters Tabs -->
            <div style="display: flex; gap: 0.5rem; background: rgba(0,0,0,0.2); padding: 0.25rem; border-radius: 8px;">
              <button id="filter-all" class="tab-btn active" style="padding: 0.4rem 0.8rem; font-size: 0.8rem;">Semua (<span id="filter-all-count">0</span>)</button>
              <button id="filter-cash" class="tab-btn" style="padding: 0.4rem 0.8rem; font-size: 0.8rem;">Cash (<span id="filter-cash-count">0</span>)</button>
              <button id="filter-qris-cimb" class="tab-btn" style="padding: 0.4rem 0.8rem; font-size: 0.8rem;">QRIS (<span id="filter-cimb-count">0</span>)</button>
              <button id="filter-midtrans" class="tab-btn" style="padding: 0.4rem 0.8rem; font-size: 0.8rem;">Midtrans (<span id="filter-mid-count">0</span>)</button>
            </div>
          </div>

          <div class="table-wrapper">
            <table>
              <thead>
                <tr>
                  <th>Nomor Invoice</th>
                  <th>Waktu</th>
                  <th>Metode</th>
                  <th>Detail Pembelian</th>
                  <th>Status Pembayaran</th>
                  <th>Rekonsiliasi</th>
                  <th>Catatan</th>
                </tr>
              </thead>
              <tbody id="transactions-table-body"></tbody>
            </table>
          </div>
        </div>
      </section>

      <!-- ============================================== -->
      <!-- 3. SCREEN: RECONCILIATION -->
      <!-- ============================================== -->
      <section id="screen-reconciliation" class="app-screen">
        <div class="grid-3">
          <div class="card kpi-card" style="border-left: 4px solid var(--accent-blue);">
            <div class="kpi-data">
              <span class="kpi-title">Tercatat di Kasir (POS)</span>
              <h3 id="recon-total-pos" class="kpi-value">Rp 0</h3>
              <span style="font-size:0.75rem; color:var(--text-muted);">Sistem internal Sector Seven</span>
            </div>
          </div>
          <div class="card kpi-card" style="border-left: 4px solid var(--accent-emerald);">
            <div class="kpi-data">
              <span class="kpi-title">Penyelesaian Bank/Gateway</span>
              <h3 id="recon-total-settled" class="kpi-value">Rp 0</h3>
              <span style="font-size:0.75rem; color:var(--text-muted);">Total transaksi yang cocok</span>
            </div>
          </div>
          <div class="card kpi-card" style="border-left: 4px solid var(--accent-amber);">
            <div class="kpi-data">
              <span class="kpi-title">Anomali Terdeteksi</span>
              <h3 id="recon-anomalies-count" class="kpi-value">0</h3>
              <span style="font-size:0.75rem; color:var(--accent-rose); font-weight:600;"><i class="fas fa-exclamation-circle"></i> Perlu verifikasi manual</span>
            </div>
          </div>
        </div>

        <div class="card" style="display: flex; flex-direction: column; gap: 1rem;">
          <div style="display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid var(--glass-border); padding-bottom: 1rem;">
            <div>
              <h3 style="font-size: 1.2rem; font-weight: 700;">Rekonsiliasi Transaksi Gateway (QRIS CIMB & Midtrans)</h3>
              <p style="font-size: 0.85rem; color: var(--text-secondary); margin-top: 0.2rem;">Lakukan verifikasi otomatis dengan membandingkan data invoice kasir terhadap mutasi bank.</p>
            </div>
            <button class="btn-primary" onclick="triggerAutoReconciliation()">
              <i class="fas fa-bolt"></i> Auto-Match Settlements
            </button>
          </div>

          <div class="table-wrapper">
            <table>
              <thead>
                <tr>
                  <th>Nomor Invoice</th>
                  <th>Metode</th>
                  <th>Total POS</th>
                  <th>Status Bayar</th>
                  <th>Status Pencocokan</th>
                  <th>Catatan / Keterangan</th>
                  <th>Tindakan Manual</th>
                </tr>
              </thead>
              <tbody id="reconciliation-table-body"></tbody>
            </table>
          </div>
        </div>
      </section>

      <!-- ============================================== -->
      <!-- 4. SCREEN: INVENTORY -->
      <!-- ============================================== -->
      <section id="screen-inventory" class="app-screen">
        <div class="tabs-container">
          <button id="tab-inv-items" class="tab-btn active" onclick="toggleInventoryTab('items')">Daftar Bahan Baku</button>
          <button id="tab-inv-movements" class="tab-btn" onclick="toggleInventoryTab('movements')">Log Pergerakan Stok</button>
        </div>

        <!-- VIEW: ITEMS LIST -->
        <div id="inventory-items-view" class="card" style="display: flex; flex-direction: column; gap: 1rem;">
          <div class="table-wrapper">
            <table>
              <thead>
                <tr>
                  <th>Nama Bahan Baku</th>
                  <th>Jumlah Stok Saat Ini</th>
                  <th>Batas Minimum (Threshold)</th>
                  <th>Kondisi</th>
                  <th>Pembaruan Terakhir</th>
                  <th>Tindakan</th>
                </tr>
              </thead>
              <tbody id="inventory-table-body"></tbody>
            </table>
          </div>
        </div>

        <!-- VIEW: MOVEMENTS LOG -->
        <div id="inventory-movements-view" class="card" style="display: none;">
          <div class="table-wrapper">
            <table>
              <thead>
                <tr>
                  <th>Waktu</th>
                  <th>Nama Bahan Baku</th>
                  <th>Tipe Log</th>
                  <th>Kuantitas</th>
                  <th>Alasan / Keterangan</th>
                </tr>
              </thead>
              <tbody id="movements-table-body"></tbody>
            </table>
          </div>
        </div>
      </section>

      <!-- ============================================== -->
      <!-- 5. SCREEN: RECIPES -->
      <!-- ============================================== -->
      <section id="screen-recipes" class="app-screen">
        <div style="display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid var(--glass-border); padding-bottom: 1rem;">
          <div>
            <h3 style="font-size: 1.25rem; font-weight: 700;">Resep Pengurangan Stok Otomatis</h3>
            <p style="font-size: 0.85rem; color: var(--text-secondary); margin-top: 0.2rem;">Atur jumlah pengurangan bahan baku mentah ketika menu produk Sector Seven terjual.</p>
          </div>
        </div>

        <div id="recipes-cards-grid" class="grid-3" style="margin-top: 1rem;"></div>
      </section>

      <!-- ============================================== -->
      <!-- 6. SCREEN: WASTE TRACKER -->
      <!-- ============================================== -->
      <section id="screen-waste" class="app-screen">
        <div class="card kpi-card" style="max-width: 400px; border-left: 4px solid var(--accent-rose);">
          <div class="kpi-data">
            <span class="kpi-title">Akumulasi Kerugian Finansial Waste</span>
            <h3 id="waste-total-loss" class="kpi-value">Rp 0</h3>
            <span style="font-size:0.75rem; color:var(--text-muted);">Kerugian bahan tumpah / rusak / kedaluwarsa</span>
          </div>
        </div>

        <div class="card" style="display: flex; flex-direction: column; gap: 1rem;">
          <div style="display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid var(--glass-border); padding-bottom: 1rem;">
            <h3 style="font-size: 1.2rem; font-weight: 700;">Laporan Riwayat Waste Bahan Mentah</h3>
            <button class="btn-primary" onclick="openModal('modal-add-waste')">
              <i class="fas fa-dumpster"></i> Catat Waste Baru
            </button>
          </div>

          <div class="table-wrapper">
            <table>
              <thead>
                <tr>
                  <th>Waktu Kejadian</th>
                  <th>Bahan Baku</th>
                  <th>Volume Waste</th>
                  <th>Alasan Kerusakan</th>
                  <th>Kerugian Finansial</th>
                </tr>
              </thead>
              <tbody id="waste-table-body"></tbody>
            </table>
          </div>
        </div>
      </section>

      <!-- ============================================== -->
      <!-- 7. SCREEN: REPORTS -->
      <!-- ============================================== -->
      <section id="screen-reports" class="app-screen">
        <div style="display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid var(--glass-border); padding-bottom: 1rem;" class="print-hide">
          <div>
            <h3 style="font-size: 1.25rem; font-weight: 700;">Laporan Keuangan & Operasional Otomatis</h3>
            <p style="font-size: 0.85rem; color: var(--text-secondary); margin-top: 0.2rem;">Laporan dihitung secara real-time berdasarkan query terpadu ke database SQLite.</p>
          </div>
          <button class="btn-primary" onclick="triggerPrintReport()">
            <i class="fas fa-print"></i> Cetak / Ekspor Laporan
          </button>
        </div>

        <div class="grid-2">
          <!-- Financial Income Statement card -->
          <div class="card" style="display: flex; flex-direction: column; gap: 1.25rem;">
            <div style="border-bottom: 1px solid var(--glass-border); padding-bottom: 0.75rem;">
              <h3 style="font-size: 1.1rem; font-weight: 700;">Estimasi Laba Rugi Operasional</h3>
            </div>
            
            <div style="display: flex; flex-direction: column; gap: 1rem;">
              <div style="display: flex; justify-content: space-between; align-items: center;">
                <span style="color: var(--text-secondary);">Total Pendapatan Kotor (POS)</span>
                <strong id="report-revenue">Rp 0</strong>
              </div>
              <div style="display: flex; justify-content: space-between; align-items: center;">
                <span style="color: var(--text-secondary);">Estimasi Biaya Bahan (COGS - 32%)</span>
                <strong id="report-cogs" style="color: var(--accent-amber);">Rp 0</strong>
              </div>
              <div style="display: flex; justify-content: space-between; align-items: center;">
                <span style="color: var(--text-secondary);">Total Kerugian Waste Bahan Baku</span>
                <strong id="report-waste" style="color: var(--accent-rose);">Rp 0</strong>
              </div>
              <div style="border-top: 1px solid var(--glass-border); padding-top: 1rem; display: flex; justify-content: space-between; align-items: center;">
                <span style="font-size: 1.1rem; font-weight: 600;">Estimasi Laba Bersih Bersih</span>
                <strong id="report-net-profit" style="font-size: 1.25rem; font-weight: 800; color: var(--accent-emerald);">Rp 0</strong>
              </div>
            </div>

            <!-- Visualization Bars -->
            <div style="display: flex; flex-direction: column; gap: 0.75rem; margin-top: 1rem; background: rgba(0,0,0,0.15); padding: 1rem; border-radius: 8px;">
              <div>
                <div style="display: flex; justify-content: space-between; font-size: 0.75rem; color: var(--text-secondary); margin-bottom: 0.25rem;">
                  <span>Alokasi Biaya Bahan Mentah (COGS)</span>
                  <span id="label-cogs-pct">0%</span>
                </div>
                <div style="height: 6px; background: rgba(255,255,255,0.05); border-radius: 3px; overflow: hidden;">
                  <div id="bar-cogs" style="height: 100%; background: var(--accent-amber); width: 0%;"></div>
                </div>
              </div>
              
              <div>
                <div style="display: flex; justify-content: space-between; font-size: 0.75rem; color: var(--text-secondary); margin-bottom: 0.25rem;">
                  <span>Kerugian Finansial Waste Bahan Baku</span>
                  <span id="label-waste-pct">0%</span>
                </div>
                <div style="height: 6px; background: rgba(255,255,255,0.05); border-radius: 3px; overflow: hidden;">
                  <div id="bar-waste" style="height: 100%; background: var(--accent-rose); width: 0%;"></div>
                </div>
              </div>

              <div>
                <div style="display: flex; justify-content: space-between; font-size: 0.75rem; color: var(--text-secondary); margin-bottom: 0.25rem;">
                  <span>Alokasi Margin Laba Bersih</span>
                  <span id="label-profit-pct">0%</span>
                </div>
                <div style="height: 6px; background: rgba(255,255,255,0.05); border-radius: 3px; overflow: hidden;">
                  <div id="bar-profit" style="height: 100%; background: var(--accent-emerald); width: 0%;"></div>
                </div>
              </div>
            </div>
          </div>

          <!-- Popular Products card -->
          <div class="card" style="display: flex; flex-direction: column; gap: 1.25rem;">
            <div style="border-bottom: 1px solid var(--glass-border); padding-bottom: 0.75rem;">
              <h3 style="font-size: 1.1rem; font-weight: 700;">Peringkat Penjualan Produk Populer</h3>
            </div>
            
            <div class="table-wrapper" style="margin-top: 0;">
              <table>
                <thead>
                  <tr>
                    <th>Nama Menu</th>
                    <th>Kategori</th>
                    <th>Volume Terjual</th>
                    <th>Nilai Kontribusi</th>
                  </tr>
                </thead>
                <tbody id="report-popular-products"></tbody>
              </table>
            </div>
          </div>
        </div>

        <div class="card" style="display: flex; flex-direction: column; gap: 1rem;">
          <div style="border-bottom: 1px solid var(--glass-border); padding-bottom: 0.75rem;">
            <h3 style="font-size: 1.1rem; font-weight: 700;">Status Stok Bahan Baku Di Bawah Batas Minimum</h3>
          </div>
          
          <div class="table-wrapper" style="margin-top: 0;">
            <table>
              <thead>
                <tr>
                  <th>Nama Bahan Mentah</th>
                  <th>Stok Saat Ini</th>
                  <th>Batas Minimal Alert</th>
                  <th>Status</th>
                </tr>
              </thead>
              <tbody id="report-low-stock"></tbody>
            </table>
          </div>
        </div>
      </section>

    </main>

  </div>

  <!-- ============================================== -->
  <!-- MODAL WINDOW OVERLAY CONTAINER -->
  <!-- ============================================== -->
  <div id="modal-overlay" class="modal-overlay">
    
    <!-- 1. MODAL: LOG TRANSACTION -->
    <div id="modal-add-tx" class="modal" style="display: none;">
      <div class="modal-header">
        <h3>Catat Transaksi Penjualan Baru</h3>
        <button class="close-modal" onclick="closeModal('modal-add-tx')">&times;</button>
      </div>
      <form id="tx-log-form">
        <div class="modal-body">
          <div class="form-row">
            <div class="form-group">
              <label for="tx-invoice-num">Nomor Invoice</label>
              <input type="text" id="tx-invoice-num" class="form-control" required readonly>
            </div>
            <div class="form-group">
              <label for="tx-method-select">Metode Pembayaran</label>
              <select id="tx-method-select" required>
                <option value="Cash">Cash (Tunai)</option>
                <option value="QRIS CIMB">QRIS CIMB</option>
                <option value="Midtrans">Midtrans Gateway</option>
              </select>
            </div>
          </div>
          
          <!-- Dynamic Items Selector Grid -->
          <div class="item-selection-grid">
            <label style="font-size: 0.8rem; font-weight: 700; text-transform: uppercase; color: var(--text-secondary);">Tambahkan Produk Pesanan</label>
            <div style="display: flex; gap: 0.75rem; margin-top: 0.5rem;">
              <select id="tx-product-select" style="flex: 2; padding: 0.5rem;"></select>
              <input type="number" id="tx-product-qty" class="form-control" style="flex: 1; padding: 0.5rem;" min="1" value="1">
              <button type="button" id="add-item-to-list-btn" class="btn-primary" style="padding: 0.5rem 1rem;"><i class="fas fa-plus"></i></button>
            </div>
            
            <!-- List of dynamic added items -->
            <div id="added-items-container" class="added-items-list"></div>
          </div>
          
          <div class="form-row">
            <div class="form-group">
              <label for="tx-status-select">Status Pembayaran</label>
              <select id="tx-status-select" required>
                <option value="Success">Success (Telah Lunas)</option>
                <option value="Pending">Pending (Menunggu Bayar)</option>
                <option value="Failed">Failed (Gagal)</option>
              </select>
            </div>
            <div class="form-group">
              <label for="tx-ref-id">ID Referensi Pembayaran (Bank/Gateway)</label>
              <input type="text" id="tx-ref-id" class="form-control" placeholder="cth: CIMB-88392 atau MID-9238">
            </div>
          </div>

          <div class="form-group">
            <label for="tx-notes">Catatan Transaksi</label>
            <textarea id="tx-notes" rows="2" placeholder="Masukkan keterangan tambahan jika ada..."></textarea>
          </div>
        </div>
        <div class="modal-footer">
          <strong id="tx-billing-summary" style="margin-right: auto; align-self: center; font-size: 1.05rem; color: var(--accent-blue);">Billing Total: Rp 0</strong>
          <button type="button" class="btn-secondary" onclick="closeModal('modal-add-tx')">Batal</button>
          <button type="submit" class="btn-primary">Simpan Transaksi</button>
        </div>
      </form>
    </div>

    <!-- 2. MODAL: RESTOCK INGREDIENTS -->
    <div id="modal-restock" class="modal" style="display: none;">
      <div class="modal-header">
        <h3>Restock / Tambah Stok Bahan Baku</h3>
        <button class="close-modal" onclick="closeModal('modal-restock')">&times;</button>
      </div>
      <form id="restock-form">
        <div class="modal-body">
          <input type="hidden" id="restock-ing-id">
          
          <div style="background: rgba(255,255,255,0.02); padding: 1rem; border-radius: 10px; border: 1px solid var(--glass-border); margin-bottom: 1.25rem;">
            <span style="font-size: 0.8rem; text-transform: uppercase; color: var(--text-secondary);">Nama Bahan Mentah</span>
            <h4 id="restock-name-display" style="font-size: 1.25rem; font-weight: 700; margin-top: 0.25rem; color: var(--text-primary);">Nama Bahan</h4>
          </div>

          <div class="form-group">
            <label for="restock-qty">Kuantitas Restock Masuk (<span id="restock-unit-display">unit</span>)</label>
            <input type="number" id="restock-qty" class="form-control" step="0.001" min="0.001" required placeholder="Masukkan jumlah stok masuk">
          </div>

          <div class="form-group">
            <label for="restock-reason">Catatan Restock / Supplier</label>
            <input type="text" id="restock-reason" class="form-control" required placeholder="cth: Pengiriman Supplier Lokal atau Restock Grosir">
          </div>
        </div>
        <div class="modal-footer">
          <button type="button" class="btn-secondary" onclick="closeModal('modal-restock')">Batal</button>
          <button type="submit" class="btn-primary">Simpan Stok Masuk</button>
        </div>
      </form>
    </div>

    <!-- 3. MODAL: REPORT WASTE -->
    <div id="modal-add-waste" class="modal" style="display: none;">
      <div class="modal-header">
        <h3>Catat Kerusakan / Waste Bahan Baku</h3>
        <button class="close-modal" onclick="closeModal('modal-add-waste')">&times;</button>
      </div>
      <form id="waste-log-form">
        <div class="modal-body">
          <div class="form-group">
            <label for="waste-ing-select">Bahan Baku Tumpah / Rusak</label>
            <select id="waste-ing-select" required></select>
          </div>

          <div class="form-group">
            <label for="waste-qty">Volume Kuantitas Waste</label>
            <input type="number" id="waste-qty" class="form-control" step="0.001" min="0.001" required placeholder="cth: 0.25 (untuk kg/L) atau 5 (untuk pcs)">
          </div>

          <div class="form-group">
            <label for="waste-reason">Alasan Detail Waste / Kerusakan</label>
            <textarea id="waste-reason" rows="2" required placeholder="cth: Susu tumpah tersenggol barista saat peak hour, atau bubuk kedaluwarsa"></textarea>
          </div>

          <div class="form-group">
            <label for="waste-estimated-cost">Estimasi Kerugian Finansial (IDR)</label>
            <input type="number" id="waste-estimated-cost" class="form-control" readonly style="background: rgba(255, 63, 94, 0.05); color: var(--accent-rose); font-weight: 700;">
          </div>
        </div>
        <div class="modal-footer">
          <button type="button" class="btn-secondary" onclick="closeModal('modal-add-waste')">Batal</button>
          <button type="submit" class="btn-primary" style="background: linear-gradient(135deg, var(--accent-rose) 0%, #be123c 100%); box-shadow: 0 4px 14px var(--accent-rose-glow);">Log Waste & Kurangi Stok</button>
        </div>
      </form>
    </div>

    <!-- 4. MODAL: ADD RECIPE INGREDIENT -->
    <div id="modal-add-recipe" class="modal" style="display: none;">
      <div class="modal-header">
        <h3>Hubungkan Bahan Baku ke Resep Produk</h3>
        <button class="close-modal" onclick="closeModal('modal-add-recipe')">&times;</button>
      </div>
      <form id="recipe-add-form">
        <div class="modal-body">
          <input type="hidden" id="recipe-prod-id">
          
          <div style="background: rgba(255,255,255,0.02); padding: 1rem; border-radius: 10px; border: 1px solid var(--glass-border); margin-bottom: 1.25rem;">
            <span style="font-size: 0.8rem; text-transform: uppercase; color: var(--text-secondary);">Produk Sector Seven</span>
            <h4 id="recipe-prod-name-display" style="font-size: 1.25rem; font-weight: 700; margin-top: 0.25rem; color: var(--text-primary);">Nama Produk</h4>
          </div>

          <div class="form-group">
            <label for="recipe-ing-select">Pilih Bahan Baku</label>
            <select id="recipe-ing-select" required></select>
          </div>

          <div class="form-group">
            <label for="recipe-qty-needed">Kuantitas Kebutuhan per Cup / Porsi</label>
            <input type="number" id="recipe-qty-needed" class="form-control" step="0.0001" min="0.0001" required placeholder="cth: 0.018 (untuk 18 gram biji kopi)">
          </div>
        </div>
        <div class="modal-footer">
          <button type="button" class="btn-secondary" onclick="closeModal('modal-add-recipe')">Batal</button>
          <button type="submit" class="btn-primary">Hubungkan Bahan</button>
        </div>
      </form>
    </div>

  </div>

  <!-- DB Controller & Application Scripts -->
  <script src="db.js"></script>
  <script src="app.js"></script>

</body>
</html>
