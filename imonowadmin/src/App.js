
import React, { useState, useEffect } from 'react';
import './App.css';
import { db } from './firebase';
import { ref, onValue, update } from "firebase/database";

function App() {
  const [requests, setRequests] = useState([]);
  const [apartments, setApartments] = useState([]);
  const [activeTab, setActiveTab] = useState('dashboard');
  const [totalRevenue, setTotalRevenue] = useState(0);

  useEffect(() => {
    // Fetch Requests
    const requestsRef = ref(db, 'requests');
    const unsubscribeRequests = onValue(requestsRef, (snapshot) => {
      const data = snapshot.val();
      if (data) {
        const requestsList = Object.entries(data).map(([key, value]) => ({
          id: key,
          ...value,
        }));
        requestsList.sort((a, b) => new Date(b.timestamp || 0) - new Date(a.timestamp || 0));
        setRequests(requestsList);

        // Calculate Total Revenue (10% of accepted requests)
        const revenue = requestsList
          .filter(r => r.status === 'accepted')
          .reduce((sum, r) => sum + (r.agreedPrice || 0) * 0.10, 0);
        setTotalRevenue(revenue);
      } else {
        setRequests([]);
        setTotalRevenue(0);
      }
    });

    // Fetch Apartments
    const apartmentsRef = ref(db, 'apartments');
    const unsubscribeApartments = onValue(apartmentsRef, (snapshot) => {
      const data = snapshot.val();
      if (data) {
        const apartmentsList = Object.entries(data).map(([key, value]) => ({
          id: key,
          ...value,
        }));
        setApartments(apartmentsList);
      } else {
        setApartments([]);
      }
    });

    return () => {
      unsubscribeRequests();
      unsubscribeApartments();
    };
  }, []);

  const handleAction = (id, action) => {
    const requestRef = ref(db, `requests/${id}`);
    update(requestRef, { status: action });
  };

  const filteredRequests = requests.filter(req => {
    if (activeTab === 'dashboard') return req.status === 'pending';
    if (activeTab === 'history') return req.status !== 'pending';
    return true;
  });

  return (
    <div className="App-container">
      <aside className="sidebar">
        <div className="logo">
          <h2>Imonow</h2>
          <span>Admin Panel</span>
        </div>
        <nav>
          <button
            className={activeTab === 'dashboard' ? 'active' : ''}
            onClick={() => setActiveTab('dashboard')}
          >
            <span className="icon">📊</span> Dashboard
          </button>
          <button
            className={activeTab === 'apartments' ? 'active' : ''}
            onClick={() => setActiveTab('apartments')}
          >
            <span className="icon">🏢</span> Apartments
          </button>
          <button
            className={activeTab === 'history' ? 'active' : ''}
            onClick={() => setActiveTab('history')}
          >
            <span className="icon">📜</span> History
          </button>
          <button
            className={activeTab === 'payments' ? 'active' : ''}
            onClick={() => setActiveTab('payments')}
          >
            <span className="icon">💰</span> Payments
          </button>
        </nav>
      </aside>

      <main className="main-content">
        <header className="top-bar">
          <h1>{activeTab.charAt(0).toUpperCase() + activeTab.slice(1)}</h1>
          <div className="user-profile">Admin</div>
        </header>

        <div className="content-area">
          {activeTab === 'payments' && (
            <div className="payments-view">
              <div className="revenue-card">
                <h3>Total Revenue (10% Commission)</h3>
                <div className="amount">${totalRevenue.toFixed(2)}</div>
                <p>From {requests.filter(r => r.status === 'accepted').length} completed rentals</p>
              </div>

              <h3>Recent Transactions</h3>
              <div className="transaction-list">
                {requests.filter(r => r.status === 'accepted').map(req => (
                  <div key={req.id} className="transaction-item">
                    <div className="trans-info">
                      <h4>{req.apartmentTitle}</h4>
                      <p>{req.seekerName} • {new Date(req.timestamp).toLocaleDateString()}</p>
                    </div>
                    <div className="trans-amount">
                      +${((req.agreedPrice || 0) * 0.10).toFixed(2)}
                    </div>
                  </div>
                ))}
              </div>
            </div>
          )}

          {activeTab === 'apartments' && (
            <div className="grid-view">
              {apartments.map(apt => (
                <div key={apt.id} className="apartment-card">
                  {apt.imageUrls && apt.imageUrls[0] && (
                    <img src={apt.imageUrls[0]} alt={apt.title} className="apartment-image" />
                  )}
                  <div className="apartment-details">
                    <h3>{apt.title}</h3>
                    <p className="price">${apt.price}/mo</p>
                    <p className="location">{apt.location}</p>
                    <div className="owner-tag">Owner: {apt.ownerName}</div>
                  </div>
                </div>
              ))}
            </div>
          )}

          {(activeTab === 'dashboard' || activeTab === 'history') && (
            <div className="request-list">
              {filteredRequests.length === 0 ? (
                <div className="empty-state">No requests found.</div>
              ) : (
                filteredRequests.map(req => (
                  <div key={req.id} className={`request-card ${req.status}`}>
                    <div className="card-header">
                      <h3>{req.apartmentTitle || 'Apartment Request'}</h3>
                      <span className={`status-badge ${req.status}`}>{req.status}</span>
                    </div>
                    <div className="card-body">
                      <p><strong>Seeker:</strong> {req.seekerName}</p>
                      <p><strong>Phone:</strong> {req.seekerPhone}</p>
                      <p><strong>Persons:</strong> {req.numberOfPersons}</p>
                      <p><strong>Price:</strong> ${req.agreedPrice}</p>
                      <p className="timestamp">{req.timestamp ? new Date(req.timestamp).toLocaleString() : ''}</p>
                    </div>
                    {req.status === 'pending' && (
                      <div className="card-actions">
                        <button
                          className="btn-accept"
                          onClick={() => handleAction(req.id, 'accepted')}
                        >
                          Accept
                        </button>
                        <button
                          className="btn-decline"
                          onClick={() => handleAction(req.id, 'declined')}
                        >
                          Decline
                        </button>
                      </div>
                    )}
                  </div>
                ))
              )}
            </div>
          )}
        </div>
      </main>
    </div>
  );
}

export default App;
