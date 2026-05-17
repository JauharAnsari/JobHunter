import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../data/models/offer_model.dart';
import '../bloc/job_bloc.dart';
import '../bloc/job_event.dart';
import '../bloc/job_state.dart';

class JobsOfferedTab extends StatefulWidget {
  const JobsOfferedTab({super.key});

  @override
  State<JobsOfferedTab> createState() => _JobsOfferedTabState();
}

class _JobsOfferedTabState extends State<JobsOfferedTab> with SingleTickerProviderStateMixin {
  late TabController _subTabController;
  List<OfferModel> _allOffers = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _subTabController = TabController(length: 2, vsync: this);
    _fetchOffers();
  }

  void _fetchOffers() {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    context.read<JobBloc>().add(FetchOfferedJobs());
  }

  void _updateOfferStatusLocally(String offerId, String newStatus) {
    setState(() {
      final index = _allOffers.indexWhere((o) => o.offerId == offerId);
      if (index != -1) {
        _allOffers[index] = _allOffers[index].copyWith(status: newStatus);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<JobBloc, JobState>(
      listener: (context, state) {
        if (state is OfferedJobsLoaded) {
          setState(() {
            _allOffers = state.offers;
            _isLoading = false;
          });
        } else if (state is JobError && _isLoading) {
          setState(() {
            _error = state.message;
            _isLoading = false;
          });
        } else if (state is JobActionSuccess && state.message.startsWith("Offer")) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
        } else if (state is JobError) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Column(
        children: [
          TabBar(
            controller: _subTabController,
            tabs: const [
              Tab(text: "Via Message"),
              Tab(text: "Directly"),
            ],
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(_error!),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _fetchOffers,
                              child: const Text("Retry"),
                            ),
                          ],
                        ),
                      )
                    : TabBarView(
                        controller: _subTabController,
                        children: [
                          _buildOfferList((o) => o.source == 'message'),
                          _buildOfferList((o) => o.source != 'message'),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfferList(bool Function(OfferModel) filter) {
    final filtered = _allOffers.where(filter).toList();
    
    // Sort: active first, expired last, both by createdAt desc
    filtered.sort((a, b) {
      if (a.isExpired && !b.isExpired) return 1;
      if (!a.isExpired && b.isExpired) return -1;
      
      final aDate = DateTime.tryParse(a.createdAt) ?? DateTime.now();
      final bDate = DateTime.tryParse(b.createdAt) ?? DateTime.now();
      return bDate.compareTo(aDate);
    });

    return RefreshIndicator(
      onRefresh: () async {
        _fetchOffers();
        // Wait briefly for UI to update
        await Future.delayed(const Duration(seconds: 1));
      },
      child: filtered.isEmpty
          ? ListView( // Using ListView so RefreshIndicator works
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.5,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.local_offer_outlined, size: 80, color: Colors.grey),
                        SizedBox(height: 16),
                        Text("No offers yet", style: TextStyle(fontSize: 18, color: Colors.grey)),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                return OfferCard(
                  offer: filtered[index],
                  onStatusUpdate: _updateOfferStatusLocally,
                );
              },
            ),
    );
  }
}

class OfferCard extends StatelessWidget {
  final OfferModel offer;
  final Function(String, String) onStatusUpdate;

  const OfferCard({super.key, required this.offer, required this.onStatusUpdate});

  String _formatSalary(int value) {
    if (value >= 100000) {
      return "₹${(value / 100000).toStringAsFixed(1)}L";
    }
    return "₹$value";
  }

  @override
  Widget build(BuildContext context) {
    final isExpired = offer.isExpired;
    final isPending = offer.isPending;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: InkWell(
        onTap: () => _showOfferDetails(context),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundImage: offer.senderAvatar.isNotEmpty 
                        ? NetworkImage(offer.senderAvatar) 
                        : null,
                    child: offer.senderAvatar.isEmpty 
                        ? Text(offer.senderName.isNotEmpty ? offer.senderName[0] : "?") 
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          offer.jobTitle,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        Text(
                          offer.senderName,
                          style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusBadge(),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                offer.message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      "${offer.jobCity}, ${offer.jobState}",
                      style: const TextStyle(color: Colors.grey),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (offer.salaryMax > 0) ...[
                    const Icon(Icons.payments_outlined, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      "${_formatSalary(offer.salaryMin)} - ${_formatSalary(offer.salaryMax)}",
                      style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.timer_outlined, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    isExpired 
                        ? "Expired" 
                        : "Expires on ${DateFormat.yMMMd().format(DateTime.tryParse(offer.expiresAt) ?? DateTime.now())}",
                    style: TextStyle(color: isExpired ? Colors.red : Colors.grey, fontWeight: isExpired ? FontWeight.bold : null),
                  ),
                ],
              ),
              if (isPending && !isExpired) ...[
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => _confirmAction(context, "declined"),
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text("Decline"),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => _confirmAction(context, "accepted"),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                      child: const Text("Accept"),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    Color color;
    String text = offer.status.toUpperCase();
    if (offer.isExpired && offer.isPending) {
      color = Colors.red;
      text = "EXPIRED";
    } else {
      switch (offer.status) {
        case 'accepted': color = Colors.green; break;
        case 'pending': color = Colors.amber; break;
        case 'declined': color = Colors.red; break;
        case 'withdrawn': color = Colors.grey; break;
        default: color = Colors.blue; break;
      }
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  void _showOfferDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          top: 24, left: 24, right: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: Text(offer.jobTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
                _buildStatusBadge(),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                CircleAvatar(
                  backgroundImage: offer.senderAvatar.isNotEmpty ? NetworkImage(offer.senderAvatar) : null,
                  child: offer.senderAvatar.isEmpty ? Text(offer.senderName.isNotEmpty ? offer.senderName[0] : "?") : null,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(offer.senderName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    if (offer.senderUsername.isNotEmpty)
                      Text("@${offer.senderUsername}", style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text("Message", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.withOpacity(0.2)),
              ),
              child: Text(offer.message),
            ),
            const SizedBox(height: 24),
            if (offer.isPending && !offer.isExpired)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _confirmAction(context, "declined");
                      },
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: const BorderSide(color: Colors.red)),
                      child: const Text("Decline"),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _confirmAction(context, "accepted");
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                      child: const Text("Accept"),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  void _confirmAction(BuildContext context, String action) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(action == "accepted" ? "Accept Offer" : "Decline Offer"),
        content: Text("Are you sure you want to ${action == 'accepted' ? 'accept' : 'decline'} this offer?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _performAction(context, action);
            },
            style: ElevatedButton.styleFrom(backgroundColor: action == 'accepted' ? Colors.green : Colors.red),
            child: const Text("Confirm", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _performAction(BuildContext context, String action) {
    context.read<JobBloc>().add(RespondToOffer(offer.offerId, action));
    onStatusUpdate(offer.offerId, action);
  }
}
